#if API
    public import HTTP
    public import HTTP_Router_Interface
    public import Package_Registry

    extension Package.Registry.API: HTTP.Interface {}
#endif
