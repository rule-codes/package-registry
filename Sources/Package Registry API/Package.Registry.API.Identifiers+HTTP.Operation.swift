#if API
    public import HTTP
    import HTTP_Router
    public import HTTP_Router_Interface
    public import HTTP_Router_Reply
    import IETF_RFC_9110
    public import Package_Registry

    extension Package.Registry.API.Identifiers: HTTP.Operation {

        public static var route: HTTP.Route<Input> {
            .get
            "identifiers"
            Package.Registry.API.Located()
            Package.Registry.API.Accepting(.json)
        }
    }
#endif
