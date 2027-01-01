#if API
    import Byte
    import Git
    import HTTP
    import HTTP_Router
    import HTTP_Router_Interface
    import HTTP_Router_Reply
    import IETF_RFC_4648
    import IETF_RFC_3230
    import IETF_RFC_9110
    import IETF_RFC_9457
    import Package_Registry
    import Package_Registry_API
    import Testing
    import Version

    @Suite
    struct `Package.Registry.API Tests` {

        typealias API = Package.Registry.API

        private static let json = ("Accept", "application/vnd.swift.registry.v1+json")

        private func call(_ request: HTTP.Router.Request) throws -> API.Call {
            try API.router.call(for: request)
        }

        @Test(.tags(.`section 4`, .`section 4.1`, .`section 4.2`, .`section 4.3`, .`section 4.4`, .`section 4.5`))
        func `each request of the document is read as its call and written back unchanged`() throws {
            let (package, version) = (Example.package, Example.version)
            let examples: [(String, String, API.Call)] = [
                ("/mona/LinkedList", "json", .releases(of: package)),
                ("/mona/LinkedList/1.1.1", "json", .release(of: package, at: version)),
                ("/mona/LinkedList/1.1.1/Package.swift", "swift", .manifest(of: package, at: version, variant: nil)),
                ("/mona/LinkedList/1.1.1/Package.swift?swift-version=4.2", "swift", .manifest(of: package, at: version, variant: .init("4.2"))),
                ("/mona/LinkedList/1.1.1.zip", "zip", .archive(of: package, at: version)),
            ]
            for (target, format, expected) in examples {
                let request = try Example.request(.get, target, [("Accept", "application/vnd.swift.registry.v1+\(format)")])
                #expect(try call(request) == expected)
                #expect(try API.router.request(for: expected) == request)
            }
            #expect(
                try call(Example.request(.get, "/identifiers?url=https://github.com/mona/LinkedList", [("Accept", "application/vnd.swift.registry.v1")]))
                    == .identifiers(url: "https://github.com/mona/LinkedList")
            )
        }

        @Test(.tags(.`section 4.5`))
        func `an address in the short ssh form is looked up and written back unchanged`() throws {
            let call = API.Call.identifiers(url: "git@github.com:mona/Other.git")
            #expect(try HTTP.Law.reads(call, with: API.router))
        }

        @Test(.tags(.`section 4.1`, .`section 4.2`))
        func `a path may end in json`() throws {
            #expect(try call(Example.request(.get, "/mona/LinkedList.json")) == .releases(of: Example.package))
            #expect(try call(Example.request(.get, "/mona/LinkedList/1.1.1.json")) == .release(of: Example.package, at: Example.version))
        }

        @Test(.tags(.`section 4.2`, .`section 4.4`), arguments: ["1.0.0-a.zip", "1.0.0-a.json"])
        func `a version that ends as an extension does stays whole`(_ text: String) throws {
            let version = try #require(Version.Semantic(parsing: text))
            #expect(try HTTP.Law.reads(API.Call.release(of: Example.package, at: version), with: API.router))
            #expect(try HTTP.Law.reads(API.Call.archive(of: Example.package, at: version), with: API.router))
        }

        @Test(.tags(.`section 3.5`), arguments: [nil, "*/*", "application/vnd.swift.registry", "application/vnd.swift.registry+json", "text/html, application/vnd.swift.registry.v1+json;q=0.5"])
        func `a request without a version, or with the first, is taken`(_ accept: String?) throws {
            let request = try Example.request(.get, "/mona/LinkedList", accept.map { [("Accept", $0)] } ?? [])
            #expect(try call(request) == .releases(of: Example.package))
        }

        @Test(.tags(.`section 3.5`), arguments: ["application/vnd.swift.registry.v9+json", "application/vnd.swift.registry.v1+zip", "text/html"])
        func `a request for another version is a bad request`(_ accept: String) async throws {
            let request = try Example.request(.get, "/mona/LinkedList", [("Accept", accept)])
            #expect(await HTTP.answer(request, with: Example.registry).status == .badRequest)
        }

        @Test(.tags(.`section 4.5`))
        func `a lookup without a URL is a bad request`() async throws {
            #expect(await HTTP.answer(try Example.request(.get, "/identifiers"), with: Example.registry).status == .badRequest)
        }

        @Test(
            .tags(.`section 3.3`, .`section 3.5`),
            arguments: [
                ("/mona", "application/vnd.swift.registry.v1+json", 404),
                ("/mona/LinkedList", "text/html", 400),
                ("/identifiers", "application/vnd.swift.registry.v1+json", 400),
            ]
        )
        func `an error of the router has problem details and a version`(_ target: String, _ accept: String, _ status: Int) async throws {
            var response = await HTTP.answer(try Example.request(.get, target, [("Accept", accept)]), with: Example.registry)
            #expect(Example.fields(response)["Content-Version"] == "1")
            #expect(Example.fields(response)["Content-Type"] == "application/problem+json")
            guard case .refused(let answer) = try Package.Registry.Refusal.refusal.parse(&response) else {
                Issue.record("no answer")
                return
            }
            #expect(answer.status.code == status)
            #expect(answer.problem.detail?.isEmpty == false)
        }

        @Test(.tags(.`section 4`), arguments: ["/mona", "/mo--na/LinkedList", "/mona/Linked.List", "/mona/LinkedList/one", "/mona/LinkedList/1.1.1/Package@swift-5.swift"])
        func `another path is not found`(_ target: String) async throws {
            #expect(await HTTP.answer(try Example.request(.get, target), with: Example.registry).status == .notFound)
        }

        @Test(.tags(.`section 4.1`, .`section 4.2`, .`section 4.3`, .`section 4.3.1`, .`section 4.4`, .`section 4.4.2`, .`section 4.5`, .`section 4.6`))
        func `a client over HTTP gets what the registry answers`() async throws {
            let (package, version, registry) = (Example.package, Example.version, Example.registry)
            let other = try #require(Version.Semantic(parsing: "2.0.0"))
            let signed = Package.Registry.Submission(archive: [], signing: .init(format: .cms, archive: Example.bytes("s")))
            #expect(await HTTP.Law.answers(API.Releases.self, .init(of: package), as: registry))
            #expect(await HTTP.Law.answers(API.Releases.self, .init(of: try .init("mona.Other")), as: registry))
            for version in [version, other] {
                #expect(await HTTP.Law.answers(API.Release.self, .init(of: package, at: version), as: registry))
                #expect(await HTTP.Law.answers(API.Archive.self, .init(of: package, at: version), as: registry))
                #expect(await HTTP.Law.answers(API.Publish.self, .init(of: package, at: version, submission: .init(archive: Example.bytes("PK"))), as: registry))
            }
            for variant in [nil, Package.Registry.Manifest.Variant("4.2")] {
                #expect(await HTTP.Law.answers(API.Manifest.self, .init(of: package, at: version, variant: variant), as: registry))
            }
            #expect(await HTTP.Law.answers(API.Identifiers.self, .init(url: "https://github.com/mona/LinkedList"), as: registry))
            #expect(await HTTP.Law.answers(API.Identifiers.self, .init(url: "git@github.com:mona/Other.git"), as: registry))
            #expect(await HTTP.Law.answers(API.Publish.self, .init(of: package, at: other, submission: signed), as: registry))
        }

        @Test(.tags(.`section 4.3`))
        func `a manifest is answered with the header fields of the document`() async throws {
            let response = await HTTP.answer(try Example.request(.get, "/mona/LinkedList/1.1.1/Package.swift"), with: Example.registry)
            #expect(Example.text(response.content) == Example.manifest)
            #expect(
                Example.fields(response) == [
                    "Content-Type": "text/x-swift", "Content-Version": "1",
                    "Content-Length": "\(Example.manifest.utf8.count)",
                    "Content-Disposition": try Example.disposition(#"attachment; filename="Package.swift""#),
                    "Link": #"<\#(Example.base)/Package.swift?swift-version=4.2>; rel="alternate"; filename="Package@swift-4.2.swift"; swift-tools-version="4.2""#,
                ]
            )
        }

        @Test(.tags(.`section 4.4`, .`section 4.4.2`, .`section 4.4.3`))
        func `a signed archive is answered with the header fields of the document`() async throws {
            let response = await HTTP.answer(try Example.request(.get, "/mona/LinkedList/1.1.1.zip"), with: Example.registry)
            #expect(response.content == Example.archive.content)
            #expect(
                Example.fields(response) == [
                    "Content-Type": "application/zip", "Content-Version": "1", "Content-Length": "4",
                    "Content-Disposition": try Example.disposition(#"attachment; filename="LinkedList-1.1.1.zip""#),
                    "Link": #"<https://mirror-japanwest.example.com/mona-LinkedList-1.1.1.zip>; rel="duplicate"; geo="jp""#,
                    "Digest": "sha-256=aj2yS4vFfSzNwZiy14WOxlfzSnsskVO8BMqC1zFwh20=",
                    "X-Swift-Package-Signature-Format": "cms-1.0.0",
                    "X-Swift-Package-Signature": Example.signature.content.text,
                ]
            )
        }

        @Test(.tags(.`section 4.4`, .`section 4.4.1`), arguments: ["oqxUzyX7wa0AKPA/CqS5aDO4O7BaFOUQiSuyfepNyBI=", "a2ac54cf25fbc1ad0028f03f0aa4b96833b83bb05a14e510892bb27dea4dc812"])
        func `the Digest field of the examples of the document is read and written back`(_ encoded: String) throws {
            let field = "sha-256=\(encoded)"
            var response = try Example.response(200, [("Content-Type", "application/zip"), ("Content-Version", "1"), ("Digest", field)], "PK")
            let archive = try Package.Registry.Archive(reading: &response)
            #expect(archive.digest?[.sha256]?.encoded == encoded)
            var written = HTTP.Router.Response(status: .ok)
            try archive.write(into: &written)
            #expect(Example.fields(written)["Digest"] == field)
        }

        @Test(.tags(.`section 4.4.1`))
        func `a client checks the archive against its digest`() async throws {
            var response = await HTTP.answer(try Example.request(.get, "/mona/LinkedList/1.1.1.zip"), with: Example.registry)
            let archive = try Package.Registry.Archive(reading: &response)
            let digest = try #require(archive.digest)
            try digest.verify(archive.content)
            #expect(throws: IETF.RFC.`3230`.Error.mismatch(.sha256)) { try digest.verify(Example.bytes("PK")) }
        }

        @Test(.tags(.`section 4.4.1`))
        func `a Digest field of another form is a malformed answer`() throws {
            var response = try Example.response(200, [("Content-Type", "application/zip"), ("Digest", "sha-256")], "PK")
            #expect(throws: HTTP.Router.Error.malformed) { try Package.Registry.Archive(reading: &response) }
        }
    }
#endif
