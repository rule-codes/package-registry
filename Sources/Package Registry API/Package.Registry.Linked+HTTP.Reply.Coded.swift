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
    public import JSON

    extension Package.Registry.Linked: HTTP.Reply.Coded where Value: JSON.Coded & Copyable & Escapable {

        public static var reply: HTTP.Reply.Cases<Self> {
            HTTP.Reply.versioned(
                reading: { status, response throws(HTTP.Router.Error) in
                    guard status == .ok else { throw .malformed }
                    return Self(try HTTP.Reply.JSON(Value.coder).parse(&response), links: response.links)
                },
                writing: { value, response throws(HTTP.Router.Error) in
                    response.status = .ok
                    try HTTP.Reply.JSON(Value.coder).serialize(value.value, into: &response)
                    response.links = value.links
                }
            )
        }
    }
#endif
