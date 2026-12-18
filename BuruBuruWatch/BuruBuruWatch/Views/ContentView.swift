import SwiftUI

/// 画面全体。振動の開始・停止もここで管理する。
struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var metronome = HapticMetronome()

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            ClockFaceView()
        }
        .preferredColorScheme(.dark)
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
        .onChange(of: scenePhase, initial: true) { applyState() }
    }

    /// 画面が表示されている間だけ振動させる。
    private func applyState() {
        if scenePhase == .active {
            metronome.start()
        } else {
            metronome.stop()
        }
    }
}

#Preview {
    ContentView()
}
