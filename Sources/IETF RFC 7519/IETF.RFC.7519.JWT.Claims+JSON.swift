public import Byte
public import IETF_RFC
public import IETF_RFC_8259
internal import Time

extension IETF.RFC.`7519`.JWT.Claims {

    public init(_ bytes: [Byte]) throws(Error) {
        let value: IETF.RFC.`8259`.Value
        do throws(IETF.RFC.`8259`.Error) {
            value = try IETF.RFC.`8259`.Decode.parse(bytes)
        } catch {
            throw .json(error)
        }
        guard let json = value.object else { throw .notAnObject }
        try self.init(json: json)
    }

    public init(json: IETF.RFC.`8259`.Object) throws(Error) {
        try Self.refuseRepeated(json)
        try self.init(
            issuer: Self.string(json, "iss"),
            subject: Self.string(json, "sub"),
            audience: Self.audience(json),
            expiration: Self.date(json, "exp"),
            notBefore: Self.date(json, "nbf"),
            issued: Self.date(json, "iat"),
            identifier: Self.string(json, "jti"),
            extensions: .init(json.filter { !Self.registered.contains($0.key) })
        )
    }

    public var json: IETF.RFC.`8259`.Object {
        var members: [(key: String, value: IETF.RFC.`8259`.Value)] = []
        members.reserveCapacity(Self.registered.count + extensions.count)
        if let issuer { members.append((key: "iss", value: .string(issuer))) }
        if let subject { members.append((key: "sub", value: .string(subject))) }
        if let audience {
            let value: IETF.RFC.`8259`.Value =
                audience.count == 1 ? .string(audience[0]) : .array(.init(audience.map { .string($0) }))
            members.append((key: "aud", value: value))
        }
        if let expiration { members.append((key: "exp", value: .number(Self.number(expiration)))) }
        if let notBefore { members.append((key: "nbf", value: .number(Self.number(notBefore)))) }
        if let issued { members.append((key: "iat", value: .number(Self.number(issued)))) }
        if let identifier { members.append((key: "jti", value: .string(identifier))) }
        members.append(contentsOf: extensions)
        return .init(members)
    }

    public var bytes: [Byte] {
        IETF.RFC.`8259`.Encode.encode(.object(json)).map(Byte.init(bitPattern:))
    }
}

extension IETF.RFC.`7519`.JWT.Claims {

    static func string(
        _ json: IETF.RFC.`8259`.Object,
        _ name: String
    ) throws(Error) -> String? {
        guard let value = json[name] else { return nil }
        guard let string = value.string else { throw .invalid(name, reason: "is not a string") }
        return string
    }

    static func audience(_ json: IETF.RFC.`8259`.Object) throws(Error) -> [String]? {
        guard let value = json["aud"] else { return nil }
        if let string = value.string { return [string] }
        guard let array = value.array else {
            throw .invalid("aud", reason: "is neither a string nor an array of strings")
        }
        var audience: [String] = []
        audience.reserveCapacity(array.count)
        for element in array {
            guard let string = element.string else {
                throw .invalid("aud", reason: "is neither a string nor an array of strings")
            }
            audience.append(string)
        }
        return audience
    }

    static func date(
        _ json: IETF.RFC.`8259`.Object,
        _ name: String
    ) throws(Error) -> Time.Instant? {
        guard let value = json[name] else { return nil }
        guard let number = value.number else { throw .invalid(name, reason: "is not a number") }
        guard let date = instant(number) else {
            throw .invalid(name, reason: "is outside the range of a moment")
        }
        return date
    }
}
