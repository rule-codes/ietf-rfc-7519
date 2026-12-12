#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Binary
    import IETF_RFC_7519
    import Testing

    extension Allocations {
        static let token = "eyJhIjoxfQ.eyJiIjoyfQ.c2ln"

        static let tokenBytes: [Byte] = Array(Self.token.utf8).map(Byte.init(bitPattern:))

        static let part: [Byte] = [0x7B, 0x7D].map(Byte.init(bitPattern:))

        @Test
        func `JWT.init(header:payload:signature:) builds the two Base64URL parts it keeps`() {
            Self.record("IETF.RFC.`7519`.JWT.init(header:payload:signature:)", expected: 2) {
                do {
                    Benchmark.consume(try IETF.RFC.`7519`.JWT(header: Self.part, payload: Self.part, signature: Self.part))
                } catch {}
            }
        }

        @Test
        func `JWT.init(ascii:) builds the parts it parses`() {
            Self.record("IETF.RFC.`7519`.JWT.init(ascii:)", expected: 9) {
                do {
                    Benchmark.consume(try IETF.RFC.`7519`.JWT(ascii: Self.tokenBytes))
                } catch {}
            }
        }

        @Test
        func `JWT.init(rawValue:) builds the parts it parses`() {
            Self.record("IETF.RFC.`7519`.JWT.init(rawValue:)", expected: 10) {
                Benchmark.consume(IETF.RFC.`7519`.JWT(rawValue: Self.token))
            }
        }
    }
#endif
