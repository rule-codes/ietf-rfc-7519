public import IETF_RFC_7515

extension IETF.RFC.`7519`.JWT {

    @frozen public enum Error: Swift::Error, Hashable {

        case signature(IETF.RFC.`7515`.Error)

        case emptyPayload

        case unencodedPayload
    }
}

extension IETF.RFC.`7519`.JWT.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .signature(let error):
            return "The JWT is not a JWS: \(error)"

        case .emptyPayload:
            return "The JWT has no claims: its payload is empty"

        case .unencodedPayload:
            return "The JWT has an unencoded payload: its header states b64 as false"
        }
    }
}
