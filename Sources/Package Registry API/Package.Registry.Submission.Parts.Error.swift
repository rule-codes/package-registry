#if API
    import Package_Registry

    extension Package.Registry.Submission.Parts {

        enum Error: Swift::Error, Hashable {
            case boundary
            case malformed
        }
    }
#endif
