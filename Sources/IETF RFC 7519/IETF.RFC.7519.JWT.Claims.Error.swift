public import IETF_RFC
public import IETF_RFC_8259

extension IETF.RFC.`7519`.JWT.Claims {

    @frozen public enum Error: Swift::Error, Hashable {

        case json(IETF.RFC.`8259`.Error)

        case notAnObject

        case duplicate(String)

        case missing(String)

        case invalid(String, reason: String)

        case expired

        case notYetValid

        case audience(String)

        case issuer(String)
    }
}

extension IETF.RFC.`7519`.JWT.Claims.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .json(let error):
            return "The claims are not JSON: \(error)"

        case .notAnObject:
            return "The claims are not a JSON object"

        case .duplicate(let name):
            return "The claims hold '\(name)' twice"

        case .missing(let name):
            return "The JWT has no '\(name)' claim"

        case .invalid(let name, let reason):
            return "The '\(name)' claim \(reason)"

        case .expired:
            return "The JWT has expired"

        case .notYetValid:
            return "The JWT is not valid yet"

        case .audience(let audience):
            return "The JWT does not name '\(audience)' in its audience"

        case .issuer(let issuer):
            return "The JWT is not issued by '\(issuer)'"
        }
    }
}
