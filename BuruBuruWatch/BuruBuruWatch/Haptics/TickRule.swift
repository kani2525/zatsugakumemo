/// 振動の種類。強さの順に並べてある。
enum TickKind: CaseIterable, Sendable {
    /// 毎秒：小さく短い
    case second
    /// 10秒ごと：少し強め
    case tenSeconds
    /// 30秒ごと：強い
    case halfMinute
    /// 0秒（1分ごと）：長めの強い
    case minute
}

/// 「何秒のときにどの振動を鳴らすか」を決めるルール。
///
/// 振動を鳴らす仕組み（`HapticMetronome`）とは切り離してあるので、
/// 将来のカウントダウンモードでは別のルールに差し替えられる。
protocol TickRule: Sendable {
    /// 秒（0〜59）に切り替わる瞬間に鳴らす振動。鳴らさないときは nil。
    func kind(forSecond second: Int) -> TickKind?
}

/// 時計モードのルール。重なる場合は強いほうを優先する（0秒 > 30秒 > 10秒 > 毎秒）。
struct ClockTickRule: TickRule {
    /// false にすると、毎秒の小さい振動だけを止める（10秒・30秒・0秒は鳴る）
    var everySecondEnabled: Bool = true

    func kind(forSecond second: Int) -> TickKind? {
        switch second {
        case 0:
            return .minute
        case 30:
            return .halfMinute
        case _ where second % 10 == 0:
            return .tenSeconds
        default:
            return everySecondEnabled ? .second : nil
        }
    }
}
