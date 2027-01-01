#if API
    import HTTP
    import HTTP_Router
    import HTTP_Router_Reply
    import IETF_RFC_3986
    import IETF_RFC_8288
    import IETF_RFC_9110
    import Package_Registry
    import Package_Registry_API
    import Testing

    @Suite(.tags(.`section 4.1`))
    struct `Package.Registry.Linked Tests` {

        @Test
        func `the links of the example are found, past the one that is no URI`() throws {
            let link =
                #"<https://github.com/mona/LinkedList>; rel="canonical", <ssh://git@github.com:mona/LinkedList.git>; rel="alternate", <https://packages.example.com/mona/LinkedList/1.1.1>; rel="latest-version", <https://github.com/sponsors/mona>; rel="payment""#
            var response = try Example.response(200, [("Content-Type", "application/json"), ("Content-Version", "1"), ("Link", link)], #"{"releases":{}}"#)
            let releases = try Package.Registry.Linked<Package.Registry.Releases>.reply.parse(&response)
            #expect(releases.target(of: .canonical)?.value == "https://github.com/mona/LinkedList")
            #expect(releases.target(of: .latest)?.value == "https://packages.example.com/mona/LinkedList/1.1.1")
            #expect(releases.target(of: .payment)?.value == "https://github.com/sponsors/mona")
            #expect(releases.target(of: .alternate) == nil)
        }

        @Test
        func `the links between pages are read and written back`() throws {
            let link =
                #"<https://packages.example.com/mona/HashMap/5.0.3>; rel="latest-version", <https://packages.example.com/mona/HashMap?page=1>; rel="first", <https://packages.example.com/mona/HashMap?page=2>; rel="previous", <https://packages.example.com/mona/HashMap?page=4>; rel="next", <https://packages.example.com/mona/HashMap?page=10>; rel="last""#
            var response = try Example.response(200, [("Link", link)], #"{"releases":{}}"#)
            let releases = try Package.Registry.Linked<Package.Registry.Releases>.reply.parse(&response)
            #expect(releases.target(of: .first)?.value == "https://packages.example.com/mona/HashMap?page=1")
            #expect(releases.target(of: .next)?.value == "https://packages.example.com/mona/HashMap?page=4")
            #expect(releases.target(of: .last)?.value == "https://packages.example.com/mona/HashMap?page=10")
            var written = HTTP.Router.Response(status: .ok)
            try Package.Registry.Linked<Package.Registry.Releases>.reply.serialize(releases, into: &written)
            #expect(Example.fields(written) == ["Content-Type": "application/json", "Content-Version": "1", "Link": link])
        }
    }
#endif
