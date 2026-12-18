import Testing
@testable import BuruBuruWatch

struct ClockTickRuleTests {
    let rule = ClockTickRule(everySecondEnabled: true)

    @Test func 零秒は長めの強い振動() {
        #expect(rule.kind(forSecond: 0) == .minute)
    }

    @Test func 三十秒は強い振動() {
        #expect(rule.kind(forSecond: 30) == .halfMinute)
    }

    @Test(arguments: [10, 20, 40, 50])
    func 十秒ごとは少し強めの振動(second: Int) {
        #expect(rule.kind(forSecond: second) == .tenSeconds)
    }

    @Test(arguments: [1, 9, 11, 29, 31, 59])
    func それ以外は毎秒の振動(second: Int) {
        #expect(rule.kind(forSecond: second) == .second)
    }

    @Test func 毎秒をオフにしても節目は鳴る() {
        let quiet = ClockTickRule(everySecondEnabled: false)
        #expect(quiet.kind(forSecond: 1) == nil)
        #expect(quiet.kind(forSecond: 59) == nil)
        #expect(quiet.kind(forSecond: 0) == .minute)
        #expect(quiet.kind(forSecond: 30) == .halfMinute)
        #expect(quiet.kind(forSecond: 40) == .tenSeconds)
    }
}
