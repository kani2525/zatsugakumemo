import Foundation

/// 端末の時計の「秒が切り替わる瞬間」を求める計算。
enum SecondBoundary {
    /// 次に振動を鳴らす秒の切り替わり時刻を返す。
    ///
    /// - Parameters:
    ///   - now: 現在時刻
    ///   - previous: 前回鳴らした（予約した）切り替わり時刻。同じ秒で2回鳴らさないために使う
    ///   - minimumLead: 予約に必要な余裕。これより近い切り替わりは間に合わないので飛ばす
    /// - Returns: `now + minimumLead` より後で、`previous` より後の、最初のちょうどの秒
    static func next(after now: Date, previous: Date?, minimumLead: TimeInterval) -> Date {
        let earliest = now.timeIntervalSince1970 + minimumLead
        var t = floor(earliest) + 1

        // すでに予約した秒は飛ばす。
        // ただし端末の時計が過去に戻された場合（2秒以上先になる場合）は今の時計に合わせ直す。
        if let p = previous?.timeIntervalSince1970, t <= p, p + 1 - earliest < 2 {
            t = p + 1
        }
        return Date(timeIntervalSince1970: t)
    }
}
