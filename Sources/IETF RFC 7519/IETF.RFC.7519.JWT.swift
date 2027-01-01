public import ASCII
public import Binary
public import IETF_RFC_7515

extension IETF.RFC.`7519` {

    @frozen public struct JWT: Hashable {

        public let jws: IETF.RFC.`7515`.JWS

        public init(_ jws: IETF.RFC.`7515`.JWS) throws(Error) {
            guard jws.header.extensions["b64"]?.bool != false else { throw .unencodedPayload }
            guard !jws.payload.isEmpty else { throw .emptyPayload }
            self.jws = jws
        }
    }
}

extension IETF.RFC.`7519`.JWT {

    public init(header: [Byte], payload: [Byte], signature: [Byte]) throws(Error) {
        try self.init { () throws(IETF.RFC.`7515`.Error) in
            try IETF.RFC.`7515`.JWS(header: header, payload: payload, signature: signature)
        }
    }

    public init(_ text: some StringProtocol) throws(Error) {
        try self.init { () throws(IETF.RFC.`7515`.Error) in try IETF.RFC.`7515`.JWS(text) }
    }

    private init(_ jws: () throws(IETF.RFC.`7515`.Error) -> IETF.RFC.`7515`.JWS) throws(Error) {
        let read: IETF.RFC.`7515`.JWS
        do throws(IETF.RFC.`7515`.Error) {
            read = try jws()
        } catch {
            throw .signature(error)
        }
        try self.init(read)
    }

    public var header: IETF.RFC.`7515`.Header { jws.header }

    public var payload: [Byte] { jws.payload }

    public var signature: [Byte] { jws.signature }

    public var signingInput: [Byte] { jws.signingInput }
}

extension IETF.RFC.`7519`.JWT: ASCII.Parseable {

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        try self.init { () throws(IETF.RFC.`7515`.Error) in try IETF.RFC.`7515`.JWS(ascii: bytes) }
    }
}

extension IETF.RFC.`7519`.JWT: ASCII.Serializable, Binary.Serializable {

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: borrowing Self,
        into buffer: inout Buffer
    ) where Buffer.Element == ASCII.Code {
        IETF.RFC.`7515`.JWS.serialize(value.jws, into: &buffer)
    }

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: borrowing Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        buffer.append(contentsOf: value.jws.serialized)
    }
}

extension IETF.RFC.`7519`.JWT: Swift::RawRepresentable {

    public var rawValue: String { jws.description }

    public init?(rawValue: String) {
        do throws(Error) {
            try self.init(rawValue)
        } catch {
            return nil
        }
    }
}
