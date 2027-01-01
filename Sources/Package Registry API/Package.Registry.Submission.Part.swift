#if API
    import Package_Registry

    extension Package.Registry.Submission {

        enum Part: String, CaseIterable, Hashable {
            case archive = "source-archive"
            case archiveSignature = "source-archive-signature"
            case metadata
            case metadataSignature = "metadata-signature"
        }
    }

    extension Package.Registry.Submission.Part {

        var type: String {
            switch self {
            case .archive: "application/zip"
            case .metadata: "application/json"
            case .archiveSignature, .metadataSignature: "application/octet-stream"
            }
        }
    }
#endif
