import SwiftUI

/// 画面全体。
struct ContentView: View {
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            ClockFaceView()
        }
        .preferredColorScheme(.dark)
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
    }
}

#Preview {
    ContentView()
}
