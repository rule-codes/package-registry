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

    extension Package.Registry.Redirectable: HTTP.Reply.Coded where Value: Package.Registry.Redirected {

        public static var reply: HTTP.Reply.Cases<Self> {
            HTTP.Reply.versioned(
                reading: { status, response throws(HTTP.Router.Error) in
                    guard status != .seeOther else {
                        guard let location = try response.location() else { throw .malformed }
                        return .elsewhere(location)
                    }
                    guard status == .ok else { throw .malformed }
                    return .here(try Value(reading: &response))
                },
                writing: { value, response throws(HTTP.Router.Error) in
                    switch value {
                    case .here(let value):
                        response.status = .ok
                        try value.write(into: &response)

                    case .elsewhere(let location):
                        response.status = .seeOther
                        try response.locate(location)
                    }
                }
            )
        }
    }
#endif
