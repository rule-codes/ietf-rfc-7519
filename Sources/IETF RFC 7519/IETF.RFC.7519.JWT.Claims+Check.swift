public import IETF_RFC
public import Time

extension IETF.RFC.`7519`.JWT.Claims {

    public func check(at now: Time.Instant, leeway: Swift.Duration) throws(Error) {
        if let expiration, now - expiration >= leeway { throw .expired }
        if let notBefore, notBefore - now > leeway { throw .notYetValid }
    }

    public func check(audience expected: String) throws(Error) {
        guard let audience else { throw .missing("aud") }
        guard audience.contains(expected) else { throw .audience(expected) }
    }

    public func check(issuer expected: String) throws(Error) {
        guard let issuer else { throw .missing("iss") }
        guard issuer == expected else { throw .issuer(expected) }
    }
}
