#if API
    import HTTP
    import HTTP_Router
    import HTTP_Router_Reply
    import IETF_RFC_3986
    import IETF_RFC_9110
    import Package_Registry
    import Package_Registry_API
    import Testing

    @Suite
    struct `Package.Registry.Publication+HTTP.Reply.Coded Tests` {

        private static let submission = "https://packages.example.com/submissions/90D8CC77-A576-47AE-A531-D6402C4E33BC"

        @Test(.tags(.`section 4.6.3.1`, .`section 4.6.3.2`))
        func `the examples of the document are read and written back unchanged`() throws {
            let examples: [(HTTP.Router.Response, Package.Registry.Publication)] = [
                (
                    try Example.response(201, [("Content-Version", "1"), ("Location", "https://packages.example.com/github.com/mona/LinkedList/1.1.1")]),
                    .published(at: try .init("https://packages.example.com/github.com/mona/LinkedList/1.1.1"))
                ),
                (
                    try Example.response(202, [("Content-Version", "1"), ("Location", Self.submission), ("Retry-After", "120")]),
                    .accepted(at: try .init(Self.submission), retry: try .init("120"))
                ),
            ]
            for (example, expected) in examples {
                var response = example
                #expect(try Package.Registry.Publication.reply.parse(&response) == expected)
                var written = HTTP.Router.Response(status: .ok)
                try Package.Registry.Publication.reply.serialize(expected, into: &written)
                #expect(written.status == example.status)
                #expect(Example.fields(written) == Example.fields(example))
            }
        }

        @Test(.tags(.`section 4.6.3.2`))
        func `an accepted submission must say where it is followed`() throws {
            var response = try Example.response(202)
            #expect(throws: HTTP.Router.Error.malformed) { try Package.Registry.Publication.reply.parse(&response) }
        }
    }
#endif
