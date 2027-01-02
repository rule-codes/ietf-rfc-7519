# ietf-rfc-7519

An independent implementation of IETF RFC 7519. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you need to split a JSON Web Token in compact form into its header, payload and signature, or to put one together from those parts.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

Only this package's own tests cover it: no public test program and no public test data does.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-7519", branch: "main")`
- `.product(name: "IETF RFC 7519", package: "ietf-rfc-7519")`
- `.product(name: "IETF RFC 7519 Standard Library Integration", package: "ietf-rfc-7519")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 7519` (library)
- `IETF RFC 7519 Standard Library Integration` (library)

## Traits

- `Byte`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_7519

- `IETF.RFC.7519` (enum)
- `IETF.RFC.7519.JWT` (struct)
- `IETF.RFC.7519.JWT.Claims` (struct)
- `IETF.RFC.7519.JWT.Claims.Error` (enum)
- `IETF.RFC.7519.JWT.Error` (enum)

## Later documents

- Follows RFC 8725: Section 3 of RFC 8725 asks that the caller choose algorithms, that none not be verified and that issuer and audience be checkable. This package verifies no signature itself and offers those claim checks.
- Follows RFC 7797: Section 7 of RFC 7797 says a JWT must not use b64 with a false value: a JWS header that states b64 as false is no JWT here.

## Notice

The notices of third-party material are in [NOTICE.md](NOTICE.md).
