import Foundation

/// ある瞬間の「時・分・秒」。表示用の文字列もここで作る。
struct ClockTime: Equatable, Sendable {
    let hour: Int
    let minute: Int
    let second: Int

    init(hour: Int, minute: Int, second: Int) {
        self.hour = hour
        self.minute = minute
        self.second = second
    }

    init(date: Date, calendar: Calendar = .current) {
        let c = calendar.dateComponents([.hour, .minute, .second], from: date)
        self.init(hour: c.hour ?? 0, minute: c.minute ?? 0, second: c.second ?? 0)
    }

    /// 例: "09:05"
    var hourMinuteText: String { String(format: "%02d:%02d", hour, minute) }

    /// 例: "07"
    var secondText: String { String(format: "%02d", second) }

    /// 例: "09:05:07"
    var fullText: String { "\(hourMinuteText):\(secondText)" }
}
