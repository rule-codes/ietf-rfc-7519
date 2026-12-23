public import ASCII
public import Binary

extension IETF.RFC.`7519` {

    @frozen public struct JWT {

        public let header: [Byte]

        public let payload: [Byte]

        public let signature: [Byte]

        package let headerBase64URL: [ASCII.Code]

        package let payloadBase64URL: [ASCII.Code]

        private init(
            __unchecked: Void,
            header: [Byte],
            payload: [Byte],
            signature: [Byte],
            headerBase64URL: [ASCII.Code],
            payloadBase64URL: [ASCII.Code]
        ) {
            self.header = header
            self.payload = payload
            self.signature = signature
            self.headerBase64URL = headerBase64URL
            self.payloadBase64URL = payloadBase64URL
        }

        public init(
            header: [Byte],
            payload: [Byte],
            signature: [Byte]
        ) throws(Error) {
            guard !header.isEmpty else {
                throw Error.emptyHeader
            }
            guard !payload.isEmpty else {
                throw Error.emptyPayload
            }

            let headerBase64URL = IETF.RFC.`4648`.Base64.URL.encode(header)
            let payloadBase64URL = IETF.RFC.`4648`.Base64.URL.encode(payload)

            self.init(

                __unchecked: (),
                header: header,
                payload: payload,
                signature: signature,
                headerBase64URL: headerBase64URL,
                payloadBase64URL: payloadBase64URL
            )
        }

    }
}

extension IETF.RFC.`7519`.JWT {

    public var signingInput: [Byte] {
        var result: [Byte] = []
        result.reserveCapacity(headerBase64URL.count + 1 + payloadBase64URL.count)
        result.append(contentsOf: headerBase64URL.lazy.map { $0.byte })
        result.append(ASCII.Code.period.byte)
        result.append(contentsOf: payloadBase64URL.lazy.map { $0.byte })
        return result
    }
}

extension IETF.RFC.`7519`.JWT: ASCII.Parseable {

    public init(_ string: some StringProtocol) throws(Error) {
        let text = String(string)
        _ = try Self.periods(text.utf8) { text }
        try self.init(asciiBytes: text.utf8.lazy.map(Byte.init(bitPattern:)))
    }

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        try self.init(asciiBytes: Array(bytes))
    }

    private init<Bytes: Swift::Collection<Byte>>(asciiBytes bytes: Bytes) throws(Error) {
        let (first, second) = try Self.periods(bytes.lazy.map { $0.bitPattern }) {
            String(decoding: bytes.map { $0.bitPattern }, as: UTF8.self)
        }

        let headerBase64URLCodes: [ASCII.Code] = bytes[..<first].map { ASCII.Code(unchecked: $0) }
        let payloadBase64URLCodes: [ASCII.Code] = bytes[bytes.index(after: first)..<second].map {
            ASCII.Code(unchecked: $0)
        }
        let signatureBase64URLCodes = bytes[bytes.index(after: second)...].lazy.map { ASCII.Code(unchecked: $0) }

        guard !headerBase64URLCodes.isEmpty else {
            throw Error.emptyHeader
        }
        guard let header = IETF.RFC.`4648`.Base64.URL.decode(headerBase64URLCodes) else {
            throw Error.invalidBase64URL(
                String(ascii: headerBase64URLCodes),
                component: "header"
            )
        }

        guard !payloadBase64URLCodes.isEmpty else {
            throw Error.emptyPayload
        }
        guard let payload = IETF.RFC.`4648`.Base64.URL.decode(payloadBase64URLCodes) else {
            throw Error.invalidBase64URL(
                String(ascii: payloadBase64URLCodes),
                component: "payload"
            )
        }

        let signature: [Byte]
        if signatureBase64URLCodes.isEmpty {
            signature = []
        } else {
            guard let decoded = IETF.RFC.`4648`.Base64.URL.decode(signatureBase64URLCodes) else {
                throw Error.invalidBase64URL(
                    String(ascii: Array(signatureBase64URLCodes)),
                    component: "signature"
                )
            }
            signature = decoded
        }

        self.init(

            __unchecked: (),
            header: header,
            payload: payload,
            signature: signature,
            headerBase64URL: headerBase64URLCodes,
            payloadBase64URL: payloadBase64URLCodes
        )
    }
}

extension IETF.RFC.`7519`.JWT {
    private static func periods<Bytes: Swift::Collection<UInt8>>(
        _ bytes: Bytes,
        text: () -> String
    ) throws(Error) -> (first: Bytes.Index, second: Bytes.Index) {
        guard !bytes.isEmpty else { throw Error.empty }

        var first: Bytes.Index?
        var second: Bytes.Index?

        for index in bytes.indices {
            let byte = bytes[index]
            guard byte < 0x80 else { throw Error.invalidFormat(text()) }
            guard byte == UInt8(ascii: ".") else { continue }
            if first == nil {
                first = index
            } else if second == nil {
                second = index
            } else {
                throw Error.invalidFormat(text())
            }
        }

        guard let first, let second else { throw Error.invalidFormat(text()) }
        return (first, second)
    }
}

extension IETF.RFC.`7519`.JWT: ASCII.Serializable, Binary.Serializable {

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == ASCII.Code {
        buffer.append(contentsOf: value.headerBase64URL)
        buffer.append(ASCII.Code.period)
        buffer.append(contentsOf: value.payloadBase64URL)
        buffer.append(ASCII.Code.period)

        IETF.RFC.`4648`.Base64.URL.encode(value.signature, into: &buffer, padding: .omitted)
    }

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        serializeBytes(value, into: &buffer)
    }

    private static func serializeBytes<Buffer: RangeReplaceableCollection>(
        _ jwt: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {

        buffer.append(contentsOf: jwt.headerBase64URL.lazy.map { $0.byte })
        buffer.append(ASCII.Code.period.byte)
        buffer.append(contentsOf: jwt.payloadBase64URL.lazy.map { $0.byte })
        buffer.append(ASCII.Code.period.byte)

        var signatureEncoded: [ASCII.Code] = []
        IETF.RFC.`4648`.Base64.URL.encode(jwt.signature, into: &signatureEncoded, padding: .omitted)
        buffer.append(contentsOf: signatureEncoded.map { $0.byte })
    }
}

extension IETF.RFC.`7519`.JWT: Swift::RawRepresentable {

    public var rawValue: String {
        String(decoding: serialized, as: UTF8.self)
    }

    public init?(rawValue: String) {
        do throws(Error) {
            try self.init(rawValue)
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`7519`.JWT: Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(header)
        hasher.combine(payload)
        hasher.combine(signature)
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.header == rhs.header
            && lhs.payload == rhs.payload
            && lhs.signature == rhs.signature
    }
}
