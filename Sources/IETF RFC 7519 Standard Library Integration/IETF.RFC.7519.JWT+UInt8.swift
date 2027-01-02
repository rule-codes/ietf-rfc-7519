#if Byte
    internal import Byte
    public import IETF_RFC_7519

    extension IETF.RFC.`7519`.JWT {

        @_disfavoredOverload

        public init(
            header: [UInt8],
            payload: [UInt8],
            signature: [UInt8]
        ) throws(Error) {
            try self.init(
                header: [Byte](bitPatterns: header),
                payload: [Byte](bitPatterns: payload),
                signature: [Byte](bitPatterns: signature)
            )
        }
    }
#endif
