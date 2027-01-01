#if API
    public import HTTP
    public import HTTP_Router
    public import IETF_RFC_9110
    public import Package_Registry

    extension Package.Registry {

        public protocol Redirected: Sendable {

            init(reading response: inout HTTP.Router.Response) throws(HTTP.Router.Error)

            func write(into response: inout HTTP.Router.Response) throws(HTTP.Router.Error)
        }
    }
#endif
