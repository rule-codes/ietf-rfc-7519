#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Binary
    import IETF_RFC_7519
    import Testing

    extension Allocations {
        static let token = "eyJhbGciOiJub25lIn0.eyJiIjoyfQ.c2ln"

        static let tokenBytes: [Byte] = Array(Self.token.utf8).map(Byte.init(bitPattern:))

        static let part: [Byte] = [Byte](utf8: #"{"alg":"none"}"#)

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
