import SwiftUI
import UIKit

/// 画面全体。設定の保存と、振動の開始・停止もここで管理する。
struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var metronome = HapticMetronome()

    // 設定はアプリを閉じても残るよう端末に保存する
    @AppStorage("hapticsEnabled") private var hapticsEnabled = true
    @AppStorage("everySecondEnabled") private var everySecondEnabled = true

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 0) {
                ClockFaceView()
                ControlBar(hapticsEnabled: $hapticsEnabled, everySecondEnabled: $everySecondEnabled)
                    .padding(.horizontal)
                    .padding(.bottom, 8)
            }
        }
        .preferredColorScheme(.dark)
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
        .onChange(of: scenePhase, initial: true) { applyState() }
        .onChange(of: hapticsEnabled) { applyState() }
        .onChange(of: everySecondEnabled) { applyState() }
    }

    /// 今の設定と画面の状態に合わせて、自動ロックと振動を切り替える。
    private func applyState() {
        // 表示中は自動ロックしない。ほかのアプリに切り替えたら元に戻す。
        UIApplication.shared.isIdleTimerDisabled = (scenePhase == .active)

        // 振動は画面が表示されている間だけ鳴らす。
        metronome.setRule(ClockTickRule(everySecondEnabled: everySecondEnabled))
        if scenePhase == .active && hapticsEnabled {
            metronome.start()
        } else {
            metronome.stop()
        }
    }
}

#Preview {
    ContentView()
}
