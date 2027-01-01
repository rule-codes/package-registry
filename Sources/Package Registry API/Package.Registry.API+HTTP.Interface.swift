#if API
    public import HTTP
    public import HTTP_Router
    public import HTTP_Router_Interface
    import IETF_RFC_9110
    public import Package_Registry

    extension Package.Registry.API: HTTP.Interface {

        public static func failure(answering error: HTTP.Router.Error) -> (any HTTP.Failure)? {
            switch error {
            case .mismatch: Package.Registry.Refusal.refused(.notFound, "nothing is found at this address")
            case .refused(let refusal): Package.Registry.Refusal.refused(.badRequest, refusal.description)
            case .malformed: Package.Registry.Refusal.refused(.badRequest, "the request cannot be read")
            case .unprintable: Package.Registry.Refusal.refused(.internalServerError, "the answer cannot be written")
            }
        }
    }
#endif
