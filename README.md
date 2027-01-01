# swift-package-registry

Use this package when you write a client or a server for a Swift package registry and need its identifiers, requests, replies and release metadata as types.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence).

Only this package's own tests cover it: no public test program and no public test data does.

## Install

- `.package(url: "https://github.com/rule-codes/swift-package-registry", branch: "main")`
- `.product(name: "Package Registry", package: "swift-package-registry")`
- `.product(name: "Package Registry API", package: "swift-package-registry")`, which needs `traits: ["API"]` on the `.package` line

## Products

- `Package Registry` (library)
- `Package Registry API` (library)

## Traits

- `API`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Package_Registry

- `Package.Registry` (enum)
- `Package.Registry.Archive` (struct)
- `Package.Registry.Checksum` (struct)
- `Package.Registry.Identifier` (struct)
- `Package.Registry.Identifier.Error` (enum)
- `Package.Registry.Identifiers` (struct)
- `Package.Registry.Linked` (struct)
- `Package.Registry.Manifest` (struct)
- `Package.Registry.Manifest.Alternate` (struct)
- `Package.Registry.Manifest.Filename` (struct)
- `Package.Registry.Manifest.Variant` (struct)
- `Package.Registry.Media` (struct)
- `Package.Registry.Media.Error` (enum)
- `Package.Registry.Media.Format` (enum)
- `Package.Registry.Media.Version` (struct)
- `Package.Registry.Metadata` (struct)
- `Package.Registry.Metadata.Author` (struct)
- `Package.Registry.Metadata.Organization` (struct)
- `Package.Registry.Name` (struct)
- `Package.Registry.Name.Error` (enum)
- `Package.Registry.Progress` (enum)
- `Package.Registry.Publication` (enum)
- `Package.Registry.Redirectable` (enum)
- `Package.Registry.Refusal` (enum)
- `Package.Registry.Refusal.Answer` (struct)
- `Package.Registry.Release` (struct)
- `Package.Registry.Release.Resource` (struct)
- `Package.Registry.Release.Resources` (struct)
- `Package.Registry.Release.Resources.Error` (enum)
- `Package.Registry.Releases` (struct)
- `Package.Registry.Releases.Entry` (struct)
- `Package.Registry.Scope` (struct)
- `Package.Registry.Scope.Error` (enum)
- `Package.Registry.Signature` (struct)
- `Package.Registry.Signature.Format` (struct)
- `Package.Registry.Submission` (struct)
- `Package.Registry.Submission.Signing` (struct)

### Package_Registry_API

- `Package.Registry.API` (struct)
- `Package.Registry.API.Interface` (protocol)
- `Package.Registry.Redirected` (protocol)

## Operations

### `Package.Registry.API`

- `releases(of:)`: `GET`, route not read
- `release(of:at:)`: `GET`, route not read
- `manifest(of:at:variant:)`: `GET`, route not read
- `archive(of:at:)`: `GET`, route not read
- `identifiers(url:)`: `GET`, route not read
- `publish(of:at:submission:)`: `PUT`, route not read

## Left out

- Sections 1 and 2: advice that code cannot carry out. The key words, the grammar notations and the words of the document; they name no rule for a program.
- Section 3.1: in another package: rule-codes/http-client and rule-codes/http-server carry the messages; the address and its TLS are the caller's.
- HEAD and OPTIONS requests: advice that code cannot carry out. Section 4 recommends them to a server; they are the same for any HTTP API.
- Caching and ranges: in another package: rule-codes/ietf-rfc-9111 and rule-codes/ietf-rfc-9110, for sections 4.3, 4.4 and 4.5.
- Digest field: not done yet, [rule-codes/swift-package-registry#1](https://github.com/rule-codes/swift-package-registry/issues/1)
- Check of a signature: advice that code cannot carry out. Section 4.4.3 leaves it to the signature format and the configuration; the signature and its format are given to the caller.
- Section 4.5.1: advice that code cannot carry out. It tells a server how it may learn which URL belongs to a package; the property repositoryURLs is there.
- Section 4.6.3: not done yet, [rule-codes/swift-package-registry#2](https://github.com/rule-codes/swift-package-registry/issues/2)
- Sections 5 and 6: advice that code cannot carry out. The lists of references.
- Appendix A: advice that code cannot carry out. An OpenAPI description that the document calls not normative.
- Appendix C: advice that code cannot carry out. It points to an example of a server.
