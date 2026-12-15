# secret

Use this package when a server hands a client a random secret (a session, a sign-in link, an API key, a pending sign-in) and keeps only its SHA-256 digest, to check the secret when the client brings it back.

Class: composition.

## Install

- `.package(url: "https://github.com/rule-codes/secret", branch: "main")`
- `.product(name: "Secret", package: "secret")`

## Products

- `Secret` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Secret

- `Secret` (struct)

## Laws

- A `Secret` is 32 bytes drawn from the `RandomNumberGenerator` the caller passes in.
- Its text is 43 base64url characters without padding. Reading refuses padding, any other length and any other alphabet.
- Its `digest` is the SHA-256 of its bytes. Only the digest is meant to be stored.
- Two digests are compared in time that does not depend on where they differ (`NIST.FIPS.180.4.Digest ==`).
- Two secrets are equal when their bytes are, compared in time that does not depend on where they differ. A `Secret` is not printable: write its text only where it is handed to a client.
