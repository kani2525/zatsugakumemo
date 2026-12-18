import SwiftUI

/// 画面下の操作ボタン。
/// - 振動 オン/オフ：振動をすべて止める・再開する
/// - 毎秒 オン/オフ：毎秒の小さい振動だけを止める（10秒・30秒・0秒は鳴る）
struct ControlBar: View {
    @Binding var hapticsEnabled: Bool
    @Binding var everySecondEnabled: Bool
    var isSupported: Bool = HapticMetronome.isSupported

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 12) {
                Button {
                    hapticsEnabled.toggle()
                } label: {
                    Label(hapticsEnabled ? "振動 オン" : "振動 オフ",
                          systemImage: hapticsEnabled ? "iphone.radiowaves.left.and.right" : "iphone.slash")
                }
                .buttonStyle(ToggleCapsuleStyle(isOn: hapticsEnabled))

                Button {
                    everySecondEnabled.toggle()
                } label: {
                    Label(everySecondEnabled ? "毎秒 オン" : "毎秒 オフ", systemImage: "metronome")
                }
                .buttonStyle(ToggleCapsuleStyle(isOn: everySecondEnabled))
                .disabled(!hapticsEnabled)
            }
            .disabled(!isSupported)

            Text(hint)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    private var hint: String {
        if !isSupported { return "この端末では振動を使えません（シミュレーターなど）" }
        if !hapticsEnabled { return "振動は止まっています" }
        if !everySecondEnabled { return "10秒・30秒・0秒だけ振動します" }
        return "毎秒・10秒・30秒・0秒で振動します"
    }
}

/// オンのときは色付き、オフのときは灰色の大きなボタン。
private struct ToggleCapsuleStyle: ButtonStyle {
    let isOn: Bool
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.title3.weight(.semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(maxWidth: .infinity, minHeight: 56)
            .foregroundStyle(isOn ? Color.black : Color.white)
            .background(isOn ? Color.accentColor : Color.white.opacity(0.15), in: Capsule())
            .opacity(isEnabled ? (configuration.isPressed ? 0.7 : 1) : 0.35)
            .accessibilityValue(isOn ? "オン" : "オフ")
    }
}

#Preview {
    @Previewable @State var haptics = true
    @Previewable @State var everySecond = false
    ControlBar(hapticsEnabled: $haptics, everySecondEnabled: $everySecond, isSupported: true)
        .padding()
        .background(.black)
        .preferredColorScheme(.dark)
}
