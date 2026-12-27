import Binary
import IETF_RFC_7519
import IETF_RFC_8259
import Testing
import Time

@Suite struct `IETF.RFC.7519.JWT.Claims Tests` {

    typealias Claims = IETF.RFC.`7519`.JWT.Claims

    static func claims(_ json: String) throws(Claims.Error) -> Claims {
        try Claims([Byte](utf8: json))
    }

    static func moment(_ seconds: Int64, _ nanoseconds: Int32 = 0) throws(Time.Instant.Error) -> Time.Instant {
        try Time.Instant(secondsSinceUnixEpoch: seconds, nanosecondFraction: nanoseconds)
    }
}

extension `IETF.RFC.7519.JWT.Claims Tests` {

    @Test
    func `3.1 the claims of the example token are read`() throws {
        let jwt = try IETF.RFC.`7519`.JWT(
            "eyJ0eXAiOiJKV1QiLA0KICJhbGciOiJIUzI1NiJ9."
                + "eyJpc3MiOiJqb2UiLA0KICJleHAiOjEzMDA4MTkzODAsDQogImh0dHA6Ly9leGFtcGxlLmNvbS9pc19yb290Ijp0cnVlfQ."
                + "dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk"
        )
        let claims = try IETF.RFC.`7519`.JWT.Claims(jwt.payload)

        #expect(claims.issuer == "joe")
        #expect(claims.expiration == Time.Instant(secondsSinceUnixEpoch: 1_300_819_380))
        #expect(claims.extensions["http://example.com/is_root"] == .bool(true))
        #expect(claims.subject == nil)
        #expect(claims.audience == nil)
        #expect(claims.notBefore == nil)
        #expect(claims.issued == nil)
        #expect(claims.identifier == nil)
    }

    @Test
    func `6.1 the claims of the unsecured example are read`() throws {
        let jwt = try IETF.RFC.`7519`.JWT(
            "eyJhbGciOiJub25lIn0."
                + "eyJpc3MiOiJqb2UiLA0KICJleHAiOjEzMDA4MTkzODAsDQogImh0dHA6Ly9leGFtcGxlLmNvbS9pc19yb290Ijp0cnVlfQ."
        )
        #expect(try IETF.RFC.`7519`.JWT.Claims(jwt.payload).issuer == "joe")
    }
}

extension `IETF.RFC.7519.JWT.Claims Tests` {

    @Test
    func `4.1 every registered claim is read, written and read back`() throws {
        let claims = try Self.claims(
            #"{"iss":"i","sub":"s","aud":["a","b"],"exp":30,"nbf":10,"iat":20,"jti":"j","vendor":{"a":1}}"#
        )

        #expect(claims.issuer == "i")
        #expect(claims.subject == "s")
        #expect(claims.audience == ["a", "b"])
        #expect(claims.expiration == Time.Instant(secondsSinceUnixEpoch: 30))
        #expect(claims.notBefore == Time.Instant(secondsSinceUnixEpoch: 10))
        #expect(claims.issued == Time.Instant(secondsSinceUnixEpoch: 20))
        #expect(claims.identifier == "j")
        #expect(claims.extensions == ["vendor": ["a": 1]])
        #expect(try Self.Claims(claims.bytes) == claims)
        #expect(
            String(decoding: claims.bytes, as: UTF8.self)
                == #"{"iss":"i","sub":"s","aud":["a","b"],"exp":30,"nbf":10,"iat":20,"jti":"j","vendor":{"a":1}}"#
        )
    }

    @Test
    func `4.1 no claim is required`() throws {
        let claims = try Self.claims("{}")
        #expect(try claims == Self.Claims())
        #expect(claims.json.isEmpty)
    }

    @Test
    func `4.1.3 one audience is read from a text or an array and written as a text`() throws {
        let one = try Self.claims(#"{"aud":"a"}"#)
        #expect(one.audience == ["a"])
        #expect(try Self.claims(#"{"aud":["a"]}"#) == one)
        #expect(one.json["aud"] == .string("a"))
        #expect(try Self.claims(#"{"aud":[]}"#).json["aud"] == .array([]))
    }

    @Test(arguments: [
        ("iss", "1", "is not a string"),
        ("sub", "true", "is not a string"),
        ("aud", "1", "is neither a string nor an array of strings"),
        ("aud", #"["a",1]"#, "is neither a string nor an array of strings"),
        ("exp", #""1""#, "is not a number"),
        ("nbf", "null", "is not a number"),
        ("iat", "[1]", "is not a number"),
        ("jti", "1", "is not a string"),
        ("exp", "1e300", "is outside the range of a moment"),
        ("exp", "9223372036854775808", "is outside the range of a moment"),
    ])
    func `4.1 a claim of the wrong type is named`(name: String, value: String, reason: String) {
        #expect(throws: Self.Claims.Error.invalid(name, reason: reason)) {
            try Self.claims("{\"\(name)\":\(value)}")
        }
    }

    @Test(arguments: ["iss", "sub", "aud", "exp", "nbf", "iat", "jti", "vendor"])
    func `4 a claim given twice is refused`(name: String) {
        #expect(throws: Self.Claims.Error.duplicate(name)) {
            try Self.claims("{\"\(name)\":\"1\",\"\(name)\":\"2\"}")
        }
    }

    @Test
    func `4 what is no JSON object is refused`() {
        #expect(throws: Self.Claims.Error.notAnObject) { try Self.claims("[]") }
        #expect(throws: Self.Claims.Error.self) { try Self.claims("{") }
    }

    @Test
    func `4 a registered claim given as an extension is refused, and an extension given twice`() {
        #expect(throws: Self.Claims.Error.invalid("exp", reason: "is given as an extension")) {
            try Self.Claims(extensions: ["exp": 2])
        }
        #expect(throws: Self.Claims.Error.duplicate("a")) {
            try Self.Claims(extensions: .init([(key: "a", value: 1), (key: "a", value: 2)]))
        }
    }

    @Test(
        arguments: [
            ("1300819380.5", 1_300_819_380, 500_000_000),
            ("1300819380.123456789", 1_300_819_380, 123_456_789),
            ("1300819380.0000000019", 1_300_819_380, 1),
            ("1300819380.0", 1_300_819_380, 0),
            ("-1.25", -2, 750_000_000),
            ("-0.5", -1, 500_000_000),
            ("1.5e1", 15, 0),
            ("25e-1", 2, 500_000_000),
        ] as [(String, Int64, Int32)]
    )
    func `2 a NumericDate may have a fraction`(text: String, seconds: Int64, nanoseconds: Int32) throws {
        let claims = try Self.claims("{\"exp\":\(text)}")
        #expect(try claims.expiration == Self.moment(seconds, nanoseconds))
        #expect(try Self.Claims(claims.bytes) == claims)
    }

    @Test
    func `2 a fraction is written as a decimal`() throws {
        let claims = try Self.Claims(
            expiration: Self.moment(12, 50_000_000),
            notBefore: Self.moment(-2, 750_000_000)
        )
        #expect(String(decoding: claims.bytes, as: UTF8.self) == #"{"exp":12.05,"nbf":-1.25}"#)
    }
}

extension `IETF.RFC.7519.JWT.Claims Tests` {

    @Test(
        arguments: [
            (99, 0, 0, true),
            (100, 0, 0, false),
            (101, 0, 0, false),
            (99, 999_999_999, 0, true),
            (100, 0, 5, true),
            (104, 999_999_999, 5, true),
            (105, 0, 5, false),
            (106, 0, 5, false),
        ] as [(Int64, Int32, Int, Bool)]
    )
    func `4.1.4 the moment is before the expiry, within the leeway`(
        seconds: Int64,
        nanoseconds: Int32,
        leeway: Int,
        holds: Bool
    ) throws {
        let claims = try Self.Claims(expiration: Self.moment(100))
        let now = try Self.moment(seconds, nanoseconds)
        if holds {
            try claims.check(at: now, leeway: .seconds(leeway))
        } else {
            #expect(throws: Self.Claims.Error.expired) { try claims.check(at: now, leeway: .seconds(leeway)) }
        }
    }

    @Test(
        arguments: [
            (101, 0, 0, true),
            (100, 0, 0, true),
            (99, 999_999_999, 0, false),
            (99, 0, 0, false),
            (96, 0, 5, true),
            (95, 0, 5, true),
            (94, 999_999_999, 5, false),
        ] as [(Int64, Int32, Int, Bool)]
    )
    func `4.1.5 the moment is not before nbf, within the leeway`(
        seconds: Int64,
        nanoseconds: Int32,
        leeway: Int,
        holds: Bool
    ) throws {
        let claims = try Self.Claims(notBefore: Self.moment(100))
        let now = try Self.moment(seconds, nanoseconds)
        if holds {
            try claims.check(at: now, leeway: .seconds(leeway))
        } else {
            #expect(throws: Self.Claims.Error.notYetValid) { try claims.check(at: now, leeway: .seconds(leeway)) }
        }
    }

    @Test
    func `4.1 claims without exp and nbf hold at every moment`() throws {
        try Self.Claims().check(at: Time.Instant(secondsSinceUnixEpoch: .max), leeway: .zero)
        try Self.Claims().check(at: Time.Instant(secondsSinceUnixEpoch: .min), leeway: .zero)
    }

    @Test
    func `4.1.3 the audience is one of those named`() throws {
        let claims = try Self.Claims(audience: ["a", "b"])
        try claims.check(audience: "b")
        #expect(throws: Self.Claims.Error.audience("c")) { try claims.check(audience: "c") }
        #expect(throws: Self.Claims.Error.missing("aud")) { try Self.Claims().check(audience: "a") }
    }

    @Test
    func `4.1.1 the issuer is the one expected`() throws {
        let claims = try Self.Claims(issuer: "joe")
        try claims.check(issuer: "joe")
        #expect(throws: Self.Claims.Error.issuer("Joe")) { try claims.check(issuer: "Joe") }
        #expect(throws: Self.Claims.Error.missing("iss")) { try Self.Claims().check(issuer: "joe") }
    }

    @Test
    func `each error says what is wrong`() {
        let errors: [(Self.Claims.Error, String)] = [
            (.notAnObject, "The claims are not a JSON object"),
            (.duplicate("exp"), "The claims hold 'exp' twice"),
            (.missing("aud"), "The JWT has no 'aud' claim"),
            (.invalid("exp", reason: "is not a number"), "The 'exp' claim is not a number"),
            (.expired, "The JWT has expired"),
            (.notYetValid, "The JWT is not valid yet"),
            (.audience("a"), "The JWT does not name 'a' in its audience"),
            (.issuer("joe"), "The JWT is not issued by 'joe'"),
        ]
        for (error, text) in errors {
            #expect(error.description == text)
        }
    }

    @Test
    func `4 claims that are not JSON say where the text goes wrong`() {
        let error = #expect(throws: Self.Claims.Error.self) { try Self.claims("{") }
        guard case .json(let json) = error else {
            Issue.record("\(String(describing: error)) is no JSON error")
            return
        }
        #expect(error?.description == "The claims are not JSON: \(json)")
    }

    @Test
    func `4 names that only look alike are two claims`() throws {
        let claims = try Self.claims("{\"\u{E9}\":1,\"e\u{301}\":2}")
        #expect(claims.extensions.count == 2)
        #expect(claims.extensions["\u{E9}"] == 1)
        #expect(claims.extensions["e\u{301}"] == 2)
    }

    @Test(arguments: ["1.\u{4E07}", "1.\u{0665}", "1.a", "x.5", "1.-5", "-1.-5", "", "."])
    func `2 a number whose unchecked text is no decimal is refused`(text: String) {
        let number = IETF.RFC.`8259`.Number(
            unchecked: .float(1.5),
            original: .init(unchecked: [Byte](utf8: text).span)
        )
        #expect(throws: Self.Claims.Error.invalid("exp", reason: "is outside the range of a moment")) {
            try Self.Claims(json: ["exp": .number(number)])
        }
    }

    @Test(arguments: [
        "-9223372036854775808.5", "9223372036854775808.5", "-9223372036854775809.0", "1e19", "-1e19",
    ])
    func `2 a NumericDate past the seconds of an instant is refused`(text: String) {
        #expect(throws: Self.Claims.Error.invalid("nbf", reason: "is outside the range of a moment")) {
            try Self.claims("{\"nbf\":\(text)}")
        }
    }

    @Test(
        arguments: [
            ("-9223372036854775807.5", .min, 500_000_000),
            ("9223372036854775807.999999999", .max, 999_999_999),
            ("-9223372036854775808.0", .min, 0),
            ("-1e-20", -1, 999_999_999),
            ("1E1", 10, 0),
            ("0.000000001", 0, 1),
            ("-0.000000001", -1, 999_999_999),
        ] as [(String, Int64, Int32)]
    )
    func `2 a NumericDate at the edge of an instant is read and written`(
        text: String,
        seconds: Int64,
        nanoseconds: Int32
    ) throws {
        let claims = try Self.claims("{\"iat\":\(text)}")
        #expect(try claims.issued == Self.moment(seconds, nanoseconds))
        #expect(try Self.Claims(claims.bytes) == claims)
    }
}
