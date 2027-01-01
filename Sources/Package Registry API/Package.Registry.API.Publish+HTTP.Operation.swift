#if API
    public import HTTP
    import HTTP_Router
    public import HTTP_Router_Interface
    public import HTTP_Router_Reply
    import IETF_RFC_9110
    public import Package_Registry

    extension Package.Registry.API.Publish: HTTP.Operation {

        public static var route: HTTP.Route<Input> {
            .put
            Package.Registry.API.Packaged()
            Package.Registry.API.Versioned()
            Package.Registry.API.Accepting(.json)
            Package.Registry.API.Submitted()
        }
    }
#endif
