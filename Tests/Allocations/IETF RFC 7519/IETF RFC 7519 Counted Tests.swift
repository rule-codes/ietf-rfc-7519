#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Binary
    import IETF_RFC_7519
    import Testing

    extension Allocations {
        static let token = "eyJhbGciOiJub25lIn0.eyJiIjoyfQ.c2ln"

        static let tokenBytes: [Byte] = Array(Self.token.utf8).map(Byte.init(bitPattern:))

        static let part: [Byte] = [Byte](utf8: #"{"alg":"none"}"#)

        static let claims: IETF.RFC.`8259`.Object = ["iss": "joe", "exp": 1_300_819_380]

        static let extensions: IETF.RFC.`8259`.Object = ["a": 1]

        @Test
        func `JWT.Claims.init(issuer:subject:audience:expiration:notBefore:issued:identifier:extensions:) keeps the names it has seen`() {
            // CEILING: the one allocation is the set of the extensions' names, which refuses a claim given twice.
            Self.record("IETF.RFC.`7519`.JWT.Claims.init(issuer:subject:audience:expiration:notBefore:issued:identifier:extensions:)", expected: 1) {
                do throws(IETF.RFC.`7519`.JWT.Claims.Error) {
                    Benchmark.consume(try IETF.RFC.`7519`.JWT.Claims(extensions: Self.extensions))
                } catch {
                    Issue.record("the counted call is refused")
                }
            }
        }

        @Test
        func `JWT.Claims.init(json:) keeps the names it has seen`() {
            // CEILING: the set of the claims' names, which refuses a claim given twice, and the set of the extensions' names that the other init keeps.
            Self.record("IETF.RFC.`7519`.JWT.Claims.init(json:)", expected: 2) {
                do throws(IETF.RFC.`7519`.JWT.Claims.Error) {
                    Benchmark.consume(try IETF.RFC.`7519`.JWT.Claims(json: Self.claims))
                } catch {
                    Issue.record("the counted call is refused")
                }
            }
        }

        @Test
        func `JWT.init(header:payload:signature:) reads the header and builds the two Base64URL parts it keeps`() {
            Self.record("IETF.RFC.`7519`.JWT.init(header:payload:signature:)", expected: 5) {
                do {
                    Benchmark.consume(try IETF.RFC.`7519`.JWT(header: Self.part, payload: Self.part, signature: Self.part))
                } catch {
                    Issue.record("the counted call is refused")
                }
            }
        }

        @Test
        func `JWT.init(ascii:) builds the parts it parses`() {
            Self.record("IETF.RFC.`7519`.JWT.init(ascii:)", expected: 9) {
                do {
                    Benchmark.consume(try IETF.RFC.`7519`.JWT(ascii: Self.tokenBytes))
                } catch {
                    Issue.record("the counted call is refused")
                }
            }
        }

        @Test
        func `JWT.init(rawValue:) builds the parts it parses`() {
            Self.record("IETF.RFC.`7519`.JWT.init(rawValue:)", expected: 10) {
                Benchmark.consume(IETF.RFC.`7519`.JWT(rawValue: Self.token))
            }
        }

        @Test
        func `JWT.init(_:) builds the parts it parses`() {
            Self.record("IETF.RFC.`7519`.JWT.init(_: some StringProtocol)", expected: 10) {
                do {
                    Benchmark.consume(try IETF.RFC.`7519`.JWT(Self.token))
                } catch {
                    Issue.record("the counted call is refused")
                }
            }
        }
    }
#endif
