internal import IETF_RFC
internal import IETF_RFC_8259
internal import Time

extension IETF.RFC.`7519`.JWT.Claims {

    static func instant(_ number: IETF.RFC.`8259`.Number) -> Time.Instant? {
        switch number.parsed {
        case .integer(let seconds):
            return Time.Instant(secondsSinceUnixEpoch: seconds)

        case .unsigned:
            return nil

        case .float(let value):
            let text = number.original.string
            guard !text.contains(where: { $0 == "e" || $0 == "E" }) else { return instant(value) }
            return instant(decimal: text)
        }
    }

    static func instant(_ value: Double) -> Time.Instant? {
        let floored = value.rounded(.down)
        guard let seconds = Int64(exactly: floored),
            let fraction = Int32(exactly: ((value - floored) * 1_000_000_000).rounded(.down))
        else { return nil }
        return instant(seconds: seconds, nanoseconds: Swift.min(fraction, 999_999_999))
    }

    static func instant(decimal text: String) -> Time.Instant? {
        let integer = text.prefix { $0 != "." }
        let digits = text.dropFirst(integer.count).dropFirst().prefix(9) + "000000000"
        guard let whole = Int64(integer), let fraction = Int32(digits.prefix(9)) else { return nil }
        guard text.hasPrefix("-"), fraction != 0 else { return instant(seconds: whole, nanoseconds: fraction) }
        let (seconds, overflow) = whole.subtractingReportingOverflow(1)
        guard !overflow else { return nil }
        return instant(seconds: seconds, nanoseconds: 1_000_000_000 &- fraction)
    }

    static func instant(seconds: Int64, nanoseconds: Int32) -> Time.Instant? {
        do throws(Time.Instant.Error) {
            return try Time.Instant(secondsSinceUnixEpoch: seconds, nanosecondFraction: nanoseconds)
        } catch {
            return nil
        }
    }

    static func number(_ date: Time.Instant) -> IETF.RFC.`8259`.Number {
        let seconds = date.seconds
        let nanoseconds = date.nanoseconds
        guard nanoseconds != 0 else { return .init(seconds) }
        let negative = seconds < 0
        let whole = seconds < 0 ? (seconds + 1).magnitude : seconds.magnitude
        let fraction = negative ? 1_000_000_000 &- nanoseconds : nanoseconds
        var digits = String(1_000_000_000 &+ fraction).dropFirst()
        while digits.last == "0" { _ = digits.popLast() }
        let value = Double(seconds) + Double(nanoseconds) / 1_000_000_000
        let text = [Byte](utf8: "\(negative ? "-" : "")\(whole).\(digits)")
        return .init(unchecked: .float(value), original: .init(unchecked: text.span))
    }
}
