#if API
    import Byte
    import HTTP
    import HTTP_Router
    import IETF_RFC_2045
    import IETF_RFC_7578
    import Package_Registry

    extension Package.Registry.Submission {

        enum Part: String, Hashable {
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

        func content(in form: IETF.RFC.`7578`.Form.Data.Decoded) throws(HTTP.Router.Error) -> [Byte]? {
            let fields = form.fields(named: rawValue).map { $0.value.utf8.map(Byte.init(bitPattern:)) }
            let contents = fields + form.files(named: rawValue).map { $0.content.map(Byte.init(bitPattern:)) }
            guard contents.count <= 1 else { throw .malformed }
            return contents.first
        }

        func file(_ content: [Byte]) throws(HTTP.Router.Error) -> IETF.RFC.`7578`.Form.Data.File {
            do {
                return try .init(fieldName: rawValue, contentType: try .init(type), content: content.map(\.bitPattern))
            } catch {
                throw .unprintable
            }
        }
    }
#endif
