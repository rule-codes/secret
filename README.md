# secret

A random secret handed to a client and kept only as its SHA-256 digest.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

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
- `Secret.Token` (struct)

## Laws

- A `Secret` is 32 bytes drawn from the `RandomNumberGenerator` the caller passes in.
- Its text is 43 base64url characters without padding. Reading refuses padding, any other length and any other alphabet.
- Its `digest` is the SHA-256 of its bytes. Only the digest is meant to be stored.
- A `Secret.Token` is the text a client presents as a bearer token, of any length. Its `digest` is the SHA-256 of the UTF-8 bytes of its text. Only the digest is meant to be stored, for example as its `hex`.
- Two digests are compared in time that does not depend on where they differ (`NIST.FIPS.180.4.Digest ==`).
- Two secrets are equal when their bytes are, compared in time that does not depend on where they differ. A `Secret` is not printable: write its text only where it is handed to a client.
