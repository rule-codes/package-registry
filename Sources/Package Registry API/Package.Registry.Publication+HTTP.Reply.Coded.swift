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

    extension Package.Registry.Publication: HTTP.Reply.Coded {

        public static var reply: HTTP.Reply.Cases<Self> {
            HTTP.Reply.versioned(
                reading: { status, response throws(HTTP.Router.Error) in
                    switch status {
                    case .created:
                        return .published(at: try response.location())

                    case .accepted:
                        guard let location = try response.location() else { throw .malformed }
                        return .accepted(at: location, retry: response.headers[.retryAfter].first)

                    default: throw .malformed
                    }
                },
                writing: { value, response throws(HTTP.Router.Error) in
                    switch value {
                    case .published(let location):
                        response.status = .created
                        try response.locate(location)

                    case .accepted(let location, let retry):
                        response.status = .accepted
                        try response.locate(location)
                        response.set(.retryAfter, retry)
                    }
                }
            )
        }
    }
#endif
