#if API
    import HTTP
    import HTTP_Router
    import HTTP_Router_Reply
    import IETF_RFC_9110
    import Package_Registry

    extension HTTP.Reply {

        static func versioned<Value>(
            reading read: @escaping @Sendable (HTTP.Status, inout HTTP.Router.Response) throws(HTTP.Router.Error) -> Value,
            writing write: @escaping @Sendable (Value, inout HTTP.Router.Response) throws(HTTP.Router.Error) -> Void
        ) -> Cases<Value> {
            Cases(
                reading: { status, response throws(HTTP.Router.Error) in
                    if let text = response.headers[.contentVersion].first?.text {
                        guard Package.Registry.Media.Version(text) == .one else { throw .malformed }
                    }
                    return try read(status, &response)
                },
                writing: { value, _, response throws(HTTP.Router.Error) in
                    try write(value, &response)
                    response.set(.contentVersion, .init(unchecked: "\(Package.Registry.Media.Version.one)"))
                }
            )
        }
    }
#endif
