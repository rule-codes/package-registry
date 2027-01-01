#if API
    import HTTP
    import HTTP_Router
    import HTTP_Router_Interface
    import HTTP_Router_Reply
    import IETF_RFC_3986
    import IETF_RFC_9110
    import IETF_RFC_9457
    import JSON
    import Package_Registry
    import Package_Registry_API
    import Testing

    @Suite
    struct `Package.Registry.Refusal+HTTP.Failure Tests` {

        private static let type = [("Content-Version", "1"), ("Content-Type", "application/problem+json")]

        @Test(
            .tags(.`section 3.2`, .`section 3.3`, .`section 3.4`, .`section 3.5`, .`section 4.6`, .`section 4.6.1`, .`section 4.6.2`, .`section 4.6.3.2`),
            arguments: [
                (404, "release not found", nil, nil), (429, "try again in 60 seconds", nil, "60"),
                (400, "invalid API version", nil, nil), (415, "unsupported API version", nil, nil),
                (401, "sign in", nil, nil), (403, "not yours", nil, nil),
                (409, "a release with version 1.0.0 already exists", nil, nil),
                (417, "expectations aren't supported", nil, nil), (405, "publishing isn't supported", nil, nil),
                (422, "package doesn't contain a valid manifest (Package.swift) file", nil, nil),
                (422, "invalid JSON provided for release metadata", nil, nil), (413, "too large", nil, nil),
                (400, "invalid package", "https://packages.example.com/submissions/90D8CC77-A576-47AE-A531-D6402C4E33BC", nil),
                (409, "already processing a request to publish this package version", "https://packages.example.com/submissions/90D8CC77-A576-47AE-A531-D6402C4E33BC", nil),
            ] as [(Int, String, String?, String?)]
        )
        func `each error of the document is read and written back`(_ status: Int, _ detail: String, _ location: String?, _ retry: String?) throws {
            let body = #"{"detail":"\#(detail)"}"#
            var fields = Self.type + [("Content-Length", "\(body.utf8.count)")]
            if let location { fields.append(("Location", location)) }
            if let retry { fields.append(("Retry-After", retry)) }
            let example = try Example.response(status, fields, body)
            var response = example
            let refusal = try Package.Registry.Refusal.refusal.parse(&response)
            guard case .refused(let answer) = refusal else {
                Issue.record("no answer")
                return
            }
            #expect(answer.status.code == status)
            #expect(answer.problem.detail == detail)
            #expect(answer.location?.value == location)
            #expect(answer.retry?.text == retry)
            var written = HTTP.Router.Response(status: .ok)
            try Package.Registry.Refusal.refusal.serialize(refusal, into: &written)
            #expect(written.status == example.status)
            #expect(Example.fields(written) == Example.fields(example))
            #expect(written.content == example.content)
        }

        @Test(.tags(.`section 3.3`))
        func `an error without problem details is still an error`() throws {
            var response = try Example.response(502, [], "<html>")
            #expect(try Package.Registry.Refusal.refusal.parse(&response) == .refused(.init(status: .init(502), problem: .init(blank: .init(502)))))
        }

        @Test(.tags(.`section 3.5`))
        func `an answer of another version is unreadable`() async throws {
            let registry = Package.Registry.API(sending: { (_: HTTP.Router.Request) async throws -> HTTP.Router.Response in
                try Example.response(200, [("Content-Version", "2")], #"{"releases":{}}"#)
            })
            await #expect(throws: Package.Registry.Refusal.unreadable) { try await registry.releases(of: Example.package) }
        }

        @Test
        func `a registry out of reach is unreachable`() async {
            struct Down: Swift::Error {}
            let registry = Package.Registry.API(sending: { (_: HTTP.Router.Request) async throws(Down) -> HTTP.Router.Response in throw Down() })
            await #expect(throws: Package.Registry.Refusal.unreachable) { try await registry.releases(of: Example.package) }
        }
    }
#endif
