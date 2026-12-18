import Foundation
import Testing
@testable import BuruBuruWatch

struct ClockTimeTests {
    @Test func 二桁ゼロ埋めで表示する() {
        let t = ClockTime(hour: 9, minute: 5, second: 7)
        #expect(t.fullText == "09:05:07")
        #expect(t.hourMinuteText == "09:05")
        #expect(t.secondText == "07")
    }

    @Test func 日付から時分秒を取り出す() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "Asia/Tokyo"))
        let date = try #require(calendar.date(from: DateComponents(
            year: 2026, month: 1, day: 2, hour: 23, minute: 59, second: 58)))
        #expect(ClockTime(date: date, calendar: calendar) == ClockTime(hour: 23, minute: 59, second: 58))
    }
}
