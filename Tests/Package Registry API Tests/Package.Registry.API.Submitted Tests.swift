#if API
    import Byte
    import HTTP
    import HTTP_Router
    import HTTP_Router_Interface
    import IETF_RFC_7240
    import IETF_RFC_9110
    import JSON
    import Package_Registry
    import Package_Registry_API
    import Testing

    @Suite(.tags(.`section 4.6`, .`section 4.6.1`, .`section 4.6.2`))
    struct `Package.Registry.API.Submitted Tests` {

        private static func part(_ name: String, _ type: String, _ encoding: String, _ content: String) -> String {
            "--boundary\r\nContent-Disposition: form-data; name=\"\(name)\"\r\nContent-Type: \(type)\r\nContent-Transfer-Encoding: \(encoding)\r\n\r\n\(content)\r\n\r\n"
        }

        private static let signature = "l1TdTeIuGdNsO1FQ0ptD64F5nSSOsQ5WzhM6/7KsHRuLHfTsggnyIWr0DxMcBj5F40zfplwntXAgS0ynlqvlFw=="

        private static let archive = part("source-archive", "application/zip", "base64", "gHUFBgAAAAAAAAAAAAAAAAAAAAAAAA==")

        private static let parts =
            archive
            + part("source-archive-signature", "application/octet-stream", "base64", signature)
            + part("metadata", "application/json", "quoted-printable", #"{ "repositoryURLs": [] }"#)
            + part("metadata-signature", "application/octet-stream", "base64", signature)

        private func request(_ body: String, signed: Bool = true) throws -> HTTP.Router.Request {
            var fields = [
                ("Accept", "application/vnd.swift.registry.v1+json"), ("Content-Type", #"multipart/form-data;boundary="boundary""#),
                ("Expect", "100-continue"),
            ]
            if signed { fields.append(("X-Swift-Package-Signature-Format", "cms-1.0.0")) }
            return try Example.request(.put, "/mona/LinkedList/1.1.1", fields, body + "--boundary--\r\n")
        }

        @Test
        func `the example of the document is read`() throws {
            let call = try Package.Registry.API.router.call(for: request(Self.parts))
            let input = try #require(Package.Registry.API.Publish.input(from: call))
            let submission = input.submission
            #expect(input.package == Example.package)
            #expect(input.version == Example.version)
            #expect(submission.archive.count == 22)
            #expect(submission.archive.prefix(4).map(\.bitPattern) == [0x80, 0x75, 0x05, 0x06])
            #expect(try submission.described() == .init(repositoryURLs: []))
            #expect(submission.signing?.format == .cms)
            #expect(submission.signing?.archive.count == 64)
            #expect(submission.signing?.metadata == submission.signing?.archive)
        }

        @Test(.tags(.`section 4.6.3`))
        func `the preference of the document is read and written back unchanged`() throws {
            var sent = try request(Self.parts)
            sent.headers.append(try HTTP.Field(name: "Prefer", value: "respond-async, wait=300"))
            let call = try Package.Registry.API.router.call(for: sent)
            let preference = try #require(Package.Registry.API.Publish.input(from: call)?.submission.preference)
            #expect(preference.respondsAsync)
            #expect(preference.wait == 300)
            let written = try Package.Registry.API.router.request(for: call)
            #expect(written.headers[.prefer].map(\.text) == ["respond-async, wait=300"])
            #expect(try Package.Registry.API.router.call(for: written) == call)
        }

        @Test(.tags(.`section 4.6.3`), arguments: [nil, "=", ""])
        func `a submission without a preference that can be read states none`(_ field: String?) throws {
            var sent = try request(Self.parts)
            if let field { sent.headers.append(try HTTP.Field(name: "Prefer", value: field)) }
            let call = try Package.Registry.API.router.call(for: sent)
            let input = try #require(Package.Registry.API.Publish.input(from: call))
            #expect(input.submission.preference == nil)
            #expect(try Package.Registry.API.router.request(for: call).headers[.prefer].isEmpty)
        }

        @Test
        func `a submission is read back as it was written`() throws {
            let archive = (0...255).map { Byte(bitPattern: $0) } + Example.bytes("\r\n--boundary\r\n")
            for submission in [
                Package.Registry.Submission(archive: archive),
                .init(archive: archive, metadata: Example.bytes("{}"), preference: .asynchronously(wait: 300)),
                .init(archive: archive, metadata: Example.bytes("{}"), signing: .init(format: .cms, archive: archive, metadata: archive)),
            ] {
                #expect(try HTTP.Law.reads(Package.Registry.API.Call.publish(of: Example.package, at: Example.version, submission: submission), with: Package.Registry.API.router))
            }
        }

        @Test
        func `a submission without an archive, a format or an end is a bad request`() async throws {
            let bodies = [
                try request(Self.part("metadata", "application/json", "binary", "{}")),
                try request(Self.parts, signed: false),
                try request(Self.archive + Self.archive),
                try Example.request(.put, "/mona/LinkedList/1.1.1", [("Content-Type", "multipart/form-data; boundary=boundary")], Self.archive),
            ]
            for body in bodies {
                #expect(await HTTP.answer(body, with: Example.registry).status == .badRequest)
            }
        }
    }
#endif
