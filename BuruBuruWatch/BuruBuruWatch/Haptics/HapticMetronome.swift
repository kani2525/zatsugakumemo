import CoreHaptics
import Foundation
import os

/// 端末の時計の秒の切り替わりにぴったり合わせて振動させる。
///
/// ## しくみ
/// タイマーだけで「秒が変わったら鳴らす」とすると、タイマーの遅れや
/// 振動の準備時間のぶんだけ遅れてしまう。そこで、
/// 1. 秒が切り替わる少し前（`leadTime`）にタイマーで起きる
/// 2. 切り替わりまでの残り時間を Core Haptics の時間軸に直し、
///    `player.start(atTime:)` で「ちょうど切り替わる瞬間」に鳴るよう予約する
/// 3. 毎回、端末の時計から次の切り替わりを計算し直す（ずれがたまらない）
///
/// 状態はすべて専用のキュー `queue` の上だけで読み書きする。
final class HapticMetronome: @unchecked Sendable {
    /// この端末で振動が使えるか（シミュレーターや一部のiPadでは false）
    static var isSupported: Bool {
        CHHapticEngine.capabilitiesForHardware().supportsHaptics
    }

    /// 切り替わりの何秒前にタイマーで起きて予約するか
    private let leadTime: TimeInterval = 0.2

    private let queue = DispatchQueue(label: "HapticMetronome", qos: .userInteractive)
    private let log = Logger(subsystem: "BuruBuruWatch", category: "Haptics")

    private var engine: CHHapticEngine?
    private var engineNeedsStart = true
    private var patterns: [TickKind: CHHapticPattern] = [:]
    /// 予約済みのプレイヤーが鳴る前に解放されないよう、直近のものを持っておく
    private var recentPlayers: [CHHapticPatternPlayer] = []
    private var timer: DispatchSourceTimer?
    private var pendingBoundary: Date?
    private var isRunning = false
    private var rule: any TickRule = ClockTickRule()

    init() {
        queue.async { self.preparePatterns() }
    }

    // MARK: - 外から呼ぶ操作（どのスレッドから呼んでもよい）

    func start() {
        queue.async { self.startOnQueue() }
    }

    func stop() {
        queue.async { self.stopOnQueue() }
    }

    /// 振動のルールを差し替える（設定の変更など）。次の秒から反映される。
    func setRule(_ rule: some TickRule) {
        queue.async { self.rule = rule }
    }

    // MARK: - 開始・停止

    private func startOnQueue() {
        guard !isRunning, Self.isSupported else { return }
        isRunning = true
        do {
            try makeEngineIfNeeded()
            try startEngineIfNeeded()
        } catch {
            log.error("振動エンジンを開始できませんでした: \(error.localizedDescription)")
        }

        let timer = DispatchSource.makeTimerSource(flags: .strict, queue: queue)
        timer.setEventHandler { [weak self] in self?.fire() }
        self.timer = timer
        pendingBoundary = nil
        scheduleNext()
        timer.resume()
    }

    private func stopOnQueue() {
        guard isRunning else { return }
        isRunning = false
        timer?.cancel()
        timer = nil
        pendingBoundary = nil
        recentPlayers.removeAll()
        engine?.stop()
        engineNeedsStart = true
    }

    // MARK: - タイマー

    /// 次の切り替わりの `leadTime` 秒前にタイマーをセットする。
    private func scheduleNext() {
        guard let timer else { return }
        let now = Date()
        let boundary = SecondBoundary.next(after: now, previous: pendingBoundary, minimumLead: leadTime / 2)
        pendingBoundary = boundary
        let wait = max(0, boundary.timeIntervalSince(now) - leadTime)
        timer.schedule(deadline: .now() + wait, leeway: .milliseconds(1))
    }

    /// タイマーが鳴った：直後の切り替わりの瞬間に振動を予約し、次のタイマーをセットする。
    private func fire() {
        guard isRunning else { return }
        if let boundary = pendingBoundary {
            playTick(at: boundary)
        }
        scheduleNext()
    }

    private func playTick(at boundary: Date) {
        let second = Calendar.current.component(.second, from: boundary)
        guard let kind = rule.kind(forSecond: second), let pattern = patterns[kind] else { return }

        do {
            try startEngineIfNeeded()
            guard let engine else { return }
            // 今から切り替わりまでの残り時間を、エンジンの時計に足して「鳴らす時刻」にする
            let delay = boundary.timeIntervalSince(Date())
            guard delay > -0.05 else { return } // 大きく遅れたら鳴らさない（ずれた振動は混乱のもと）
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: engine.currentTime + max(0, delay))
            recentPlayers.append(player)
            if recentPlayers.count > 3 { recentPlayers.removeFirst() }
        } catch {
            log.error("振動を再生できませんでした: \(error.localizedDescription)")
            engineNeedsStart = true
        }
    }

    // MARK: - エンジン

    private func preparePatterns() {
        for kind in TickKind.allCases {
            do {
                patterns[kind] = try kind.makePattern()
            } catch {
                log.error("振動パターンを作れませんでした(\(String(describing: kind))): \(error.localizedDescription)")
            }
        }
    }

    private func makeEngineIfNeeded() throws {
        guard engine == nil else { return }
        let engine = try CHHapticEngine()
        engine.playsHapticsOnly = true
        // 毎秒鳴らすので、自動で止まらないようにしておく
        engine.isAutoShutdownEnabled = false
        // 他のアプリに音声を取られた等でエンジンが止まったら、次の振動の前に起動し直す
        engine.stoppedHandler = { [weak self] reason in
            guard let self else { return }
            self.queue.async {
                self.log.info("振動エンジンが停止しました: \(reason.rawValue)")
                self.engineNeedsStart = true
            }
        }
        engine.resetHandler = { [weak self] in
            guard let self else { return }
            self.queue.async {
                self.log.info("振動エンジンがリセットされました")
                self.engineNeedsStart = true
                if self.isRunning { try? self.startEngineIfNeeded() }
            }
        }
        self.engine = engine
        engineNeedsStart = true
    }

    private func startEngineIfNeeded() throws {
        guard engineNeedsStart, let engine else { return }
        try engine.start()
        engineNeedsStart = false
    }
}
