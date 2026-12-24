public import IETF_RFC
internal import IETF_RFC_7515
public import IETF_RFC_8259
public import Time

extension IETF.RFC.`7519`.JWT {

    @frozen public struct Claims: Hashable {

        public let issuer: String?

        public let subject: String?

        public let audience: [String]?

        public let expiration: Time.Instant?

        public let notBefore: Time.Instant?

        public let issued: Time.Instant?

        public let identifier: String?

        public let extensions: IETF.RFC.`8259`.Object

        public init(
            issuer: String? = nil,
            subject: String? = nil,
            audience: [String]? = nil,
            expiration: Time.Instant? = nil,
            notBefore: Time.Instant? = nil,
            issued: Time.Instant? = nil,
            identifier: String? = nil,
            extensions: IETF.RFC.`8259`.Object = [:]
        ) throws(Error) {
            let names = try Self.names(extensions)
            for name in Self.registered where names.contains(name) {
                throw .invalid(name, reason: "is given as an extension")
            }
            self.issuer = issuer
            self.subject = subject
            self.audience = audience
            self.expiration = expiration
            self.notBefore = notBefore
            self.issued = issued
            self.identifier = identifier
            self.extensions = extensions
        }
    }
}

extension IETF.RFC.`7519`.JWT.Claims {

    static let registered: [String] = ["iss", "sub", "aud", "exp", "nbf", "iat", "jti"]

    static func names(_ json: IETF.RFC.`8259`.Object) throws(Error) -> Set<String> {
        do throws(IETF.RFC.`7515`.Error) {
            return try IETF.RFC.`7515`.Header.names(json)
        } catch {
            guard case .duplicate(let name) = error else {
                preconditionFailure("Header.names(_:) refuses only a name given twice")
            }
            throw .duplicate(name)
        }
    }
}
