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

    extension Package.Registry.Identifiers: HTTP.Reply.Coded {

        public static var reply: HTTP.Reply.Cases<Self> {
            HTTP.Reply.versioned(
                reading: { status, response throws(HTTP.Router.Error) in
                    guard status == .ok else { throw .malformed }
                    return try HTTP.Reply.JSON(coder).parse(&response)
                },
                writing: { value, response throws(HTTP.Router.Error) in
                    response.status = .ok
                    try HTTP.Reply.JSON(coder).serialize(value, into: &response)
                }
            )
        }
    }
#endif
