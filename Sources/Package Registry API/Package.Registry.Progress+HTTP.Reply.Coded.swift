#if API
    import Byte
    import Coder
    public import HTTP
    import HTTP_Router
    public import HTTP_Router_Interface
    public import HTTP_Router_Reply
    import IETF_RFC_9110
    public import Package_Registry
    import Parser
    import Serializer
    import HTTP_Router_JSON
    import JSON

    extension Package.Registry.Progress: HTTP.Reply.Coded {

        public static var reply: HTTP.Reply.Cases<Self> {
            HTTP.Reply.versioned(
                reading: { status, response throws(HTTP.Router.Error) in
                    switch status {
                    case .accepted:
                        let retry = response.headers[.retryAfter].first
                        guard let content = response.content, !content.isEmpty else { return .processing(nil, retry: retry) }
                        return .processing(try HTTP.Reply.JSON(JSON.coder).parse(&response), retry: retry)

                    case .movedPermanently:
                        guard let location = try response.location() else { throw .malformed }
                        return .published(at: location)

                    default: throw .malformed
                    }
                },
                writing: { value, response throws(HTTP.Router.Error) in
                    switch value {
                    case .processing(let details, let retry):
                        response.status = .accepted
                        if let details { try HTTP.Reply.JSON(JSON.coder).serialize(details, into: &response) }
                        response.set(.retryAfter, retry)

                    case .published(let location):
                        response.status = .movedPermanently
                        try response.locate(location)
                    }
                }
            )
        }
    }
#endif
