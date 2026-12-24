internal import IETF_RFC
internal import IETF_RFC_8259
internal import Time

extension IETF.RFC.`7519`.JWT.Claims {

    static let nanosecondsPerSecond: Int32 = 1_000_000_000

    static let fractionDigits = 9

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
        guard let seconds = Int64(exactly: floored) else { return nil }
        let fraction = Int32((value - floored) * Double(nanosecondsPerSecond))
        return instant(seconds: seconds, nanoseconds: Swift.min(fraction, nanosecondsPerSecond - 1))
    }

    static func instant(decimal text: String) -> Time.Instant? {
        let parts = text.split(separator: ".", maxSplits: 1, omittingEmptySubsequences: false)
        guard let whole = Int64(parts[0]) else { return nil }
        var fraction: Int32 = 0
        var scale = nanosecondsPerSecond
        for digit in (parts.count == 2 ? parts[1] : "").prefix(fractionDigits) {
            guard let value = digit.wholeNumberValue else { return nil }
            scale /= 10
            fraction += Int32(value) * scale
        }
        guard text.hasPrefix("-"), fraction != 0 else { return instant(seconds: whole, nanoseconds: fraction) }
        let (seconds, overflow) = whole.subtractingReportingOverflow(1)
        guard !overflow else { return nil }
        return instant(seconds: seconds, nanoseconds: nanosecondsPerSecond - fraction)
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
        let whole = negative ? (seconds + 1).magnitude : seconds.magnitude
        let fraction = negative ? nanosecondsPerSecond - nanoseconds : nanoseconds
        var digits = String(fraction)
        digits = String(repeating: "0", count: fractionDigits - digits.count) + digits
        while digits.last == "0" { digits.removeLast() }
        let value = Double(seconds) + Double(nanoseconds) / Double(nanosecondsPerSecond)
        let text = [Byte](utf8: "\(negative ? "-" : "")\(whole).\(digits)")
        return .init(unchecked: .float(value), original: .init(unchecked: text.span))
    }
}
