import Foundation
import Testing
@testable import BuruBuruWatch

struct SecondBoundaryTests {
    private func date(_ t: TimeInterval) -> Date { Date(timeIntervalSince1970: t) }

    @Test func 次のちょうどの秒を返す() {
        #expect(SecondBoundary.next(after: date(100.3), previous: nil, minimumLead: 0.1) == date(101))
    }

    @Test func 間に合わない切り替わりは飛ばす() {
        #expect(SecondBoundary.next(after: date(100.95), previous: nil, minimumLead: 0.1) == date(102))
    }

    @Test func 予約済みの秒は繰り返さない() {
        // 101秒の0.2秒前に起きて101秒を予約した直後 → 次は102秒
        #expect(SecondBoundary.next(after: date(100.8), previous: date(101), minimumLead: 0.1) == date(102))
    }

    @Test func 時計が過去に戻されたら今の時計に合わせる() {
        #expect(SecondBoundary.next(after: date(50.5), previous: date(101), minimumLead: 0.1) == date(51))
    }

    @Test func 時計が先に進んだら今の時計に合わせる() {
        #expect(SecondBoundary.next(after: date(200.5), previous: date(101), minimumLead: 0.1) == date(201))
    }
}
