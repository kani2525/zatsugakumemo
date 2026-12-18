import SwiftUI

/// 画面いっぱいに現在時刻を表示する。
///
/// `TimelineView(.everySecond)` は端末の時計の「秒の頭」に合わせて更新されるので、
/// 表示の切り替わりと振動のタイミングがそろう。
struct ClockFaceView: View {
    var body: some View {
        TimelineView(.everySecond) { context in
            ClockDigits(time: ClockTime(date: context.date))
        }
    }
}

/// 時刻の数字部分。縦画面と横画面でレイアウトを変える。
///
/// - 横画面: 「12:34:56」を1行で
/// - 縦画面: 1行だと文字が小さくなるので「12:34」と「:56」の2段にして、できるだけ大きく
///
/// 1つの `Text` にまとめているので、時・分と秒が同じ大きさのまま枠いっぱいに拡大される。
struct ClockDigits: View {
    let time: ClockTime

    var body: some View {
        GeometryReader { geo in
            let isPortrait = geo.size.height > geo.size.width
            let separator = isPortrait ? "\n:" : ":"
            (Text(time.hourMinuteText).foregroundStyle(.white)
             + Text(separator + time.secondText).foregroundStyle(Color.accentColor))
                .font(.system(size: 400, weight: .bold, design: .rounded))
                .monospacedDigit()
                .multilineTextAlignment(.center)
                .lineLimit(isPortrait ? 2 : 1)
                .minimumScaleFactor(0.05)
                .frame(width: geo.size.width, height: geo.size.height)
        }
        .padding(.horizontal, 12)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(time.hour)時\(time.minute)分\(time.second)秒")
    }
}

#Preview("縦") {
    ClockDigits(time: ClockTime(hour: 12, minute: 34, second: 56))
        .background(.black)
}

#Preview("横", traits: .landscapeLeft) {
    ClockDigits(time: ClockTime(hour: 12, minute: 34, second: 56))
        .background(.black)
}
