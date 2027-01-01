import Binary
import IETF_RFC_7515
import Testing

@testable import IETF_RFC_7519

extension `IETF.RFC.7519.JWT Tests`.Test {

    @Test
    func `parse Valid JWT`() throws {

        let token =
            "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIiwiaWF0IjoxNTE2MjM5MDIyfQ.SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c"

        let jwt = try IETF.RFC.`7519`.JWT(token)

        let algorithm = jwt.header.algorithm
        #expect(algorithm == "HS256")
        #expect(jwt.header.type == "JWT")

        let payloadString = String(decoding: jwt.payload, as: UTF8.self)
        #expect(payloadString.contains("1234567890"))
        #expect(payloadString.contains("John Doe"))

        #expect(!jwt.signature.isEmpty)
    }

    @Test
    func `parse JWT With Empty Signature`() throws {

        let token = "eyJhbGciOiJub25lIn0.eyJzdWIiOiJ0ZXN0In0."

        let jwt = try IETF.RFC.`7519`.JWT(token)

        let algorithm = jwt.header.algorithm
        #expect(algorithm == "none")

        #expect(jwt.signature.isEmpty)
    }

    @Test
    func `parse JWT Invalid Format Too Few Parts`() {
        #expect(throws: IETF.RFC.`7519`.JWT.Error.self) {
            _ = try IETF.RFC.`7519`.JWT("invalid.token")
        }
    }

    @Test
    func `parse JWT Invalid Format Too Many Parts`() {
        #expect(throws: IETF.RFC.`7519`.JWT.Error.self) {
            _ = try IETF.RFC.`7519`.JWT("too.many.parts.here")
        }
    }

    @Test
    func `parse JWT Empty`() {
        #expect(throws: IETF.RFC.`7519`.JWT.Error.self) {
            _ = try IETF.RFC.`7519`.JWT("")
        }
    }

    @Test
    func `parse JWT Invalid Base64URL In Header`() {

        #expect(throws: IETF.RFC.`7519`.JWT.Error.self) {
            _ = try IETF.RFC.`7519`.JWT("invalid@base64.eyJzdWIiOiIxMjM0NTY3ODkwIn0.signature")
        }
    }

    @Test
    func `parse JWT Invalid Base64URL In Payload`() {
        #expect(throws: IETF.RFC.`7519`.JWT.Error.self) {
            _ = try IETF.RFC.`7519`.JWT("eyJhbGciOiJIUzI1NiJ9.invalid@base64.signature")
        }
    }

    @Test
    func `parse JWT Invalid Base64URL In Signature`() {
        #expect(throws: IETF.RFC.`7519`.JWT.Error.self) {
            _ = try IETF.RFC.`7519`.JWT(
                "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJ0ZXN0In0.invalid@base64"
            )
        }
    }

    @Test
    func `parse JWT Empty Header`() {
        #expect(throws: IETF.RFC.`7519`.JWT.Error.self) {
            _ = try IETF.RFC.`7519`.JWT(".eyJzdWIiOiJ0ZXN0In0.sig")
        }
    }

    @Test
    func `parse JWT Empty Payload`() {
        #expect(throws: IETF.RFC.`7519`.JWT.Error.self) {
            _ = try IETF.RFC.`7519`.JWT("eyJhbGciOiJIUzI1NiJ9..sig")
        }
    }

    @Test
    func `serialize JWT`() throws {

        let headerJSON = #"{"alg":"HS256","typ":"JWT"}"#
        let payloadJSON = #"{"sub":"test"}"#
        let signature: [Byte] = [Byte(0x01), Byte(0x02), Byte(0x03), Byte(0x04)]

        let jwt = try IETF.RFC.`7519`.JWT(
            header: [Byte](utf8: headerJSON),
            payload: [Byte](utf8: payloadJSON),
            signature: signature
        )

        let serialized = String(jwt)

        let parts = serialized.split(separator: ".")
        #expect(parts.count == 3)

        let parsed = try IETF.RFC.`7519`.JWT(serialized)
        #expect(parsed.header == jwt.header)
        #expect(parsed.payload == jwt.payload)
        #expect(parsed.signature == jwt.signature)
    }

    @Test
    func `serialize To Bytes`() throws {
        let headerJSON = #"{"alg":"HS256"}"#
        let payloadJSON = #"{"sub":"user"}"#
        let signature: [Byte] = [Byte(0xDE), Byte(0xAD), Byte(0xBE), Byte(0xEF)]

        let jwt = try IETF.RFC.`7519`.JWT(
            header: [Byte](utf8: headerJSON),
            payload: [Byte](utf8: payloadJSON),
            signature: signature
        )

        let bytes: [Byte] = Array(jwt)
        #expect(!bytes.isEmpty)

        let string = String(decoding: bytes, as: UTF8.self)
        #expect(string.split(separator: ".").count == 3)
    }

    @Test
    func `round Trip Preserves Original Base64URL`() throws {
        let originalToken =
            "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIiwiaWF0IjoxNTE2MjM5MDIyfQ.SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c"

        let jwt = try IETF.RFC.`7519`.JWT(originalToken)
        let serialized = String(jwt)

        #expect(serialized == originalToken)
    }

    @Test
    func `round Trip With Newly Created JWT`() throws {
        let headerJSON = #"{"alg":"RS256","kid":"key1"}"#
        let payloadJSON = #"{"iss":"test","sub":"user123"}"#
        let signature: [Byte] = Array(repeating: Byte(0xAB), count: 32)

        let jwt = try IETF.RFC.`7519`.JWT(
            header: [Byte](utf8: headerJSON),
            payload: [Byte](utf8: payloadJSON),
            signature: signature
        )

        let serialized = String(jwt)
        let parsed = try IETF.RFC.`7519`.JWT(serialized)

        #expect(parsed.header == jwt.header)
        #expect(parsed.payload == jwt.payload)
        #expect(parsed.signature == jwt.signature)
    }

    @Test
    func `signing Input Is Correct`() throws {

        let originalToken =
            "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIn0.dozjgNryP4J3jVmNHl0w5N_XgL0n3I9PlFUP0THsR8U"

        let jwt = try IETF.RFC.`7519`.JWT(originalToken)
        let signingInput = jwt.signingInput

        let signingInputString = String(decoding: signingInput, as: UTF8.self)
        #expect(
            signingInputString == "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIn0"
        )
    }

    @Test
    func `signing Input Preserves Original Encoding`() throws {

        let token = "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJ0ZXN0In0.c2lnbmF0dXJl"

        let jwt = try IETF.RFC.`7519`.JWT(token)
        let signingInput = jwt.signingInput
        let signingInputString = String(decoding: signingInput, as: UTF8.self)

        #expect(signingInputString == "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJ0ZXN0In0")
    }

    @Test
    func `create JWT From Components`() throws {
        let header: [Byte] = [Byte](utf8: #"{"alg":"HS256"}"#)
        let payload: [Byte] = [Byte](utf8: #"{"sub":"123"}"#)
        let signature: [Byte] = [Byte(0x01), Byte(0x02), Byte(0x03)]

        let jwt = try IETF.RFC.`7519`.JWT(
            header: header,
            payload: payload,
            signature: signature
        )

        #expect(jwt.header.algorithm == "HS256")
        #expect(jwt.payload == payload)
        #expect(jwt.signature == signature)
    }

    @Test
    func `create JWT With Empty Header Throws`() {
        #expect(throws: IETF.RFC.`7519`.JWT.Error.self) {
            _ = try IETF.RFC.`7519`.JWT(
                header: [Byte](),
                payload: [Byte](utf8: #"{"sub":"test"}"#),
                signature: [Byte(0x01)]
            )
        }
    }

    @Test
    func `create JWT With Empty Payload Throws`() {
        #expect(throws: IETF.RFC.`7519`.JWT.Error.self) {
            _ = try IETF.RFC.`7519`.JWT(
                header: [Byte](utf8: #"{"alg":"HS256"}"#),
                payload: [Byte](),
                signature: [Byte(0x01)]
            )
        }
    }

    @Test
    func `create JWT With Empty Signature Allowed`() throws {

        let jwt = try IETF.RFC.`7519`.JWT(
            header: [Byte](utf8: #"{"alg":"none"}"#),
            payload: [Byte](utf8: #"{"sub":"test"}"#),
            signature: []
        )

        #expect(jwt.signature.isEmpty)
    }

    @Test
    func `jwt Equality`() throws {
        let token = "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJ0ZXN0In0.c2ln"

        let jwt1 = try IETF.RFC.`7519`.JWT(token)
        let jwt2 = try IETF.RFC.`7519`.JWT(token)

        #expect(jwt1 == jwt2)
    }

    @Test
    func `jwt Inequality`() throws {
        let token1 = "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJ0ZXN0MSJ9.c2ln"
        let token2 = "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJ0ZXN0MiJ9.c2ln"

        let jwt1 = try IETF.RFC.`7519`.JWT(token1)
        let jwt2 = try IETF.RFC.`7519`.JWT(token2)

        #expect(jwt1 != jwt2)
    }

    @Test
    func `error Descriptions`() {
        #expect(IETF.RFC.`7519`.JWT.Error.emptyPayload.description.contains("payload"))
        #expect(IETF.RFC.`7519`.JWT.Error.signature(.base64URL(.header)).description.contains("Base64URL"))
    }

    @Test
    func `a critical header parameter refuses the JWT`() {
        #expect(throws: IETF.RFC.`7519`.JWT.Error.signature(.notUnderstood("b64"))) {
            _ = try IETF.RFC.`7519`.JWT(
                header: [Byte](utf8: #"{"alg":"HS256","crit":["b64"],"b64":false}"#),
                payload: [Byte](utf8: #"{"sub":"test"}"#),
                signature: []
            )
        }
    }

    @Test
    func `an unencoded payload refuses the JWT`() {
        #expect(throws: IETF.RFC.`7519`.JWT.Error.unencodedPayload) {
            _ = try IETF.RFC.`7519`.JWT(
                header: [Byte](utf8: #"{"alg":"HS256","b64":false}"#),
                payload: [Byte](utf8: #"{"sub":"test"}"#),
                signature: []
            )
        }
    }

    @Test
    func `a JWS with an understood unencoded payload is no JWT`() throws {
        let jws = try IETF.RFC.`7515`.JWS(
            header: [Byte](utf8: #"{"alg":"HS256","crit":["b64"],"b64":false}"#),
            payload: [Byte](utf8: #"{"sub":"test"}"#),
            understanding: ["b64"]
        )

        #expect(throws: IETF.RFC.`7519`.JWT.Error.unencodedPayload) {
            _ = try IETF.RFC.`7519`.JWT(jws)
        }
    }

    @Test
    func `a header that states b64 as true is a JWT`() throws {
        let jwt = try IETF.RFC.`7519`.JWT(
            header: [Byte](utf8: #"{"alg":"HS256","b64":true}"#),
            payload: [Byte](utf8: #"{"sub":"test"}"#),
            signature: []
        )

        #expect(jwt.header.algorithm == "HS256")
    }

    @Test
    func `init From String`() throws {
        let token = "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJ0ZXN0In0.c2lnbmF0dXJl"

        let jwt = try IETF.RFC.`7519`.JWT(token)

        let algorithm = jwt.header.algorithm
        #expect(algorithm == "HS256")
    }

    @Test
    func `init From Substring`() throws {
        let fullString = "prefix:eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJ0ZXN0In0.c2lnbmF0dXJl:suffix"
        let token = fullString.dropFirst(7).dropLast(7)

        let jwt = try IETF.RFC.`7519`.JWT(token)

        let algorithm = jwt.header.algorithm
        #expect(algorithm == "HS256")
    }

    @Test
    func `init From ASCII Bytes`() throws {
        let token = "eyJhbGciOiJub25lIn0.eyJzdWIiOiJ0ZXN0In0.AQID"

        let jwt = try IETF.RFC.`7519`.JWT(ascii: [Byte](utf8: token))

        #expect(try jwt == IETF.RFC.`7519`.JWT(token))
        #expect(String(jwt) == token)
    }

    @Test
    func `init From ASCII Bytes Names The Count Of Periods It Refuses`() {
        #expect(throws: IETF.RFC.`7519`.JWT.Error.signature(.periods(1))) {
            _ = try IETF.RFC.`7519`.JWT(ascii: [Byte](utf8: "invalid.token"))
        }
    }

    @Test
    func `raw Value Is The Compact Text`() throws {
        let token = "eyJhbGciOiJub25lIn0.eyJzdWIiOiJ0ZXN0In0.AQID"

        let jwt = try #require(IETF.RFC.`7519`.JWT(rawValue: token))

        #expect(jwt.rawValue == token)
    }

    @Test(arguments: [".eyJzdWIiOiJ0ZXN0In0.AQID", "eyJhbGciOiJub25lIn0..AQID"])
    func `raw Value Without A Header Or Payload Is Refused`(token: String) {
        #expect(IETF.RFC.`7519`.JWT(rawValue: token) == nil)
    }
}

extension `IETF.RFC.7519.JWT Tests`.Test {

    @Test
    func `two readings of one token are one member of a set`() throws {
        let token = "eyJhbGciOiJub25lIn0.eyJzdWIiOiJ0ZXN0In0."
        let tokens: Set = [try IETF.RFC.`7519`.JWT(token), try IETF.RFC.`7519`.JWT(token)]
        #expect(tokens.count == 1)
    }
}
