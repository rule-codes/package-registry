#if API
    import Byte
    import Git
    import HTTP
    import HTTP_Router
    import IETF_RFC_3230
    import IETF_RFC_3986
    import IETF_RFC_4648
    import IETF_RFC_6266
    import IETF_RFC_8288
    import IETF_RFC_9110
    import IETF_RFC_9457
    import JSON
    import Package_Registry
    import Package_Registry_API
    import Version

    func checked<Value, Failure: Swift::Error>(_ make: () throws(Failure) -> Value) -> Value {
        do throws(Failure) {
            return try make()
        } catch {
            fatalError("\(error)")
        }
    }

    enum Example {

        struct Missing: Swift::Error {}

        static func required<Value>(_ value: Value?) throws(Missing) -> Value {
            guard let value else { throw Missing() }
            return value
        }

        static func bytes(_ text: String) -> [Byte] { [Byte](utf8: text) }

        static func text(_ bytes: [Byte]?) -> String { String(decoding: bytes ?? [], as: UTF8.self) }

        static func request(_ method: HTTP.Method, _ target: String, _ fields: [(String, String)] = [], _ body: String? = nil) throws -> HTTP.Router.Request {
            var request = HTTP.Router.Request(method: method, target: try HTTP.Target(target))
            for (name, value) in fields { request.headers.append(try HTTP.Field(name: name, value: value)) }
            request.content = body.map(bytes)
            return request
        }

        static func response(_ status: Int, _ fields: [(String, String)] = [], _ body: String? = nil) throws -> HTTP.Router.Response {
            var response = HTTP.Router.Response(status: .init(status))
            for (name, value) in fields { response.headers.append(try HTTP.Field(name: name, value: value)) }
            response.content = body.map(bytes)
            return response
        }

        static func fields(_ response: HTTP.Router.Response) -> [String: String] {
            var fields: [String: String] = [:]
            for field in response.headers { fields[field.name.description] = field.value.text }
            return fields
        }

        static func disposition(_ text: String) throws -> String {
            HTTP.Field.Value(contentDisposition: try IETF.RFC.`6266`.ContentDisposition(text)).text
        }

        static let package = checked { try Package.Registry.Identifier("mona.LinkedList") }

        static let version = checked { try required(Version.Semantic(parsing: "1.1.1")) }

        static let base = "https://packages.example.com/mona/LinkedList/1.1.1"

        static let releaseLocation = checked { try IETF.RFC.`3986`.URI(base) }

        static let manifestLocation = checked { try IETF.RFC.`3986`.URI("\(base)/Package.swift") }

        static let alternateLocation = checked { try IETF.RFC.`3986`.URI("\(base)/Package.swift?swift-version=4.2") }

        static let alternateTools = checked { try required(Version.Tools(parsing: "4.2")) }

        static let archiveLocation = checked { try IETF.RFC.`3986`.URI("https://example.cdn.com/LinkedList.zip?key=XXX") }

        static let submissionLocation = checked { try IETF.RFC.`3986`.URI("https://packages.example.com/submissions/90D8CC77") }

        static let manifest = """
            // swift-tools-version:5.0
            import PackageDescription

            let package = Package(name: "LinkedList")
            """

        static let signature = Package.Registry.Signature(
            content: checked { try .init("l1TdTeIuGdNsO1FQ0ptD64F5nSSOsQ5WzhM6/7KsHRuLHfTsggnyIWr0DxMcBj5F40zfplwntXAgS0ynlqvlFw==") },
            format: .cms
        )

        static let archive = Package.Registry.Archive(
            content: bytes("PK\u{5}\u{6}"),
            filename: Package.Registry.Archive.filename(of: package, at: version),
            signature: signature,
            digest: checked { try .init(of: bytes("PK\u{5}\u{6}")) },
            links: [
                .init(
                    checked { try .init("https://mirror-japanwest.example.com/mona-LinkedList-1.1.1.zip") },
                    relations: [.duplicate],
                    parameters: [.init(name: checked { try .init("geo") }, value: checked { try .init("jp") })]
                )
            ]
        )

        static let releases = Package.Registry.Linked(
            Package.Registry.Releases([.init(version: version, url: nil, problem: nil)]),
            links: [.init(checked { try .init(base) }, relations: [.latest])]
        )

        static let release = Package.Registry.Linked(
            Package.Registry.Release(
                package: package,
                version: version,
                resources: checked { try .init([.init(archive: .init(of: archive.content), signature: signature)]) },
                metadata: .init(description: "One thing links to another.")
            ),
            links: [.init(checked { try .init(base) }, relations: [.latest])]
        )

        static let registry = Package.Registry.API(
            releases: { input throws(Package.Registry.Refusal) in
                guard input.package == Example.package else { throw .refused(.notFound, "package not found") }
                return releases
            },
            release: { input throws(Package.Registry.Refusal) in
                guard input.version == Example.version else { throw .refused(.notFound, "release not found") }
                return release
            },
            manifest: { input throws(Package.Registry.Refusal) in
                guard input.variant == nil else { return .elsewhere(manifestLocation) }
                return .here(
                    .init(
                        content: bytes(manifest),
                        alternates: [
                            .init(
                                url: alternateLocation,
                                filename: .init(.init("4.2")),
                                tools: alternateTools
                            )
                        ]
                    )
                )
            },
            archive: { input throws(Package.Registry.Refusal) in
                guard input.version == Example.version else { return .elsewhere(archiveLocation) }
                return .here(archive)
            },
            identifiers: { input throws(Package.Registry.Refusal) in
                guard input.url == "https://github.com/mona/LinkedList" else { throw .refused(.notFound, "no package is registered for this URL") }
                return .init(identifiers: [package])
            },
            publish: { input throws(Package.Registry.Refusal) in
                guard input.version != Example.version else {
                    throw .refused(.init(status: .conflict, problem: .init(detail: "a release with version 1.1.1 already exists"), location: nil, retry: nil))
                }
                guard input.submission.signing == nil else {
                    return .accepted(at: submissionLocation, retry: .init(unchecked: "120"))
                }
                return .published(at: releaseLocation)
            }
        )
    }
#endif
