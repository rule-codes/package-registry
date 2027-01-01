#if API
    public import HTTP
    import HTTP_Router
    public import HTTP_Router_Interface
    public import HTTP_Router_Reply
    import IETF_RFC_9110
    public import Package_Registry

    extension Package.Registry.API.Manifest: HTTP.Operation {

        public static var route: HTTP.Route<Input> {
            .get
            Package.Registry.API.Packaged()
            Package.Registry.API.Versioned()
            "Package.swift"
            HTTP.Query.Field<Package.Registry.Manifest.Variant>.Optional("swift-version")
            Package.Registry.API.Accepting(.swift)
        }
    }
#endif
