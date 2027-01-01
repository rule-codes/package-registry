#if API
    import HTTP
    import HTTP_Router
    import HTTP_Router_Reply
    import IETF_RFC_3986
    import IETF_RFC_9110
    import JSON
    import Package_Registry
    import Package_Registry_API
    import Testing

    @Suite(.tags(.`section 4.6.3.2`))
    struct `Package.Registry.Progress+HTTP.Reply.Coded Tests` {

        @Test
        func `the examples of the document are read and written back unchanged`() throws {
            let body = #"{"status":"Processing (2/3 steps complete)","steps":[{"name":"Validate metadata","status":"complete"}]}"#
            let examples: [(HTTP.Router.Response, Package.Registry.Progress)] = [
                (
                    try Example.response(202, [("Content-Version", "1"), ("Content-Type", "application/json"), ("Retry-After", "120")], body),
                    .processing(try JSON(jsonString: body), retry: try .init("120"))
                ),
                (try Example.response(202, [("Content-Version", "1")]), .processing(nil, retry: nil)),
                (
                    try Example.response(301, [("Content-Version", "1"), ("Location", Example.base)]),
                    .published(at: try .init(Example.base))
                ),
            ]
            for (example, expected) in examples {
                var response = example
                #expect(try Package.Registry.Progress.reply.parse(&response) == expected)
                var written = HTTP.Router.Response(status: .ok)
                try Package.Registry.Progress.reply.serialize(expected, into: &written)
                #expect(written.status == example.status)
                #expect(Example.fields(written) == Example.fields(example))
                #expect(written.content == example.content)
            }
        }
    }
#endif
