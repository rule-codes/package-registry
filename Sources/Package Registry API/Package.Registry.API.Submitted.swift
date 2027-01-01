#if API
    import Byte
    import Coder
    import HTTP
    import HTTP_Router
    import HTTP_Router_Multipart
    import IETF_RFC_7240
    import IETF_RFC_7578
    import IETF_RFC_9110
    import Package_Registry
    import Parser
    import Serializer

    extension Package.Registry.API {

        struct Submitted: Hashable {

        }
    }

    extension Package.Registry.API.Submitted: Parsing, Serializing, Coding {

        typealias Input = HTTP.Router.Request

        typealias Output = Package.Registry.Submission

        typealias Buffer = HTTP.Router.Request

        typealias Failure = HTTP.Router.Error

        typealias Body = Never

        borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let format = input.headers[.signatureFormat].first.map { Package.Registry.Signature.Format($0.text) }
            input.headers.remove(.signatureFormat)
            let preference = IETF.RFC.`7240`.Prefer(input.headers[.prefer])
            input.headers.remove(.prefer)
            let form = try HTTP.Body.multipart.parse(&input)
            guard let archive = try Package.Registry.Submission.Part.archive.content(in: form) else { throw .malformed }
            let metadata = try Package.Registry.Submission.Part.metadata.content(in: form)
            guard let signature = try Package.Registry.Submission.Part.archiveSignature.content(in: form) else {
                return Package.Registry.Submission(archive: archive, metadata: metadata, preference: preference)
            }
            guard let format else {
                throw .refused(.init(.header(HTTP.Field.Name.signatureFormat.description), expected: "a signature format"))
            }
            return Package.Registry.Submission(
                archive: archive,
                metadata: metadata,
                signing: .init(
                    format: format,
                    archive: signature,
                    metadata: try Package.Registry.Submission.Part.metadataSignature.content(in: form)
                ),
                preference: preference
            )
        }

        borrowing func serialize(_ output: borrowing Output, into buffer: inout Buffer) throws(Failure) {
            var files = [try Package.Registry.Submission.Part.archive.file(output.archive)]
            if let signing = output.signing {
                files.append(try Package.Registry.Submission.Part.archiveSignature.file(signing.archive))
                buffer.headers.remove(.signatureFormat)
                buffer.headers.append(HTTP.Field(name: .signatureFormat, value: try .printed(signing.format.description)))
            }
            if let preference = output.preference {
                buffer.headers.remove(.prefer)
                buffer.headers.append(HTTP.Field(name: .prefer, value: .init(prefer: preference)))
            }
            if let metadata = output.metadata {
                files.append(try Package.Registry.Submission.Part.metadata.file(metadata))
            }
            if let metadataSignature = output.signing?.metadata {
                files.append(try Package.Registry.Submission.Part.metadataSignature.file(metadataSignature))
            }
            try HTTP.Body.multipart.serialize(.init(fields: [], files: files), into: &buffer)
        }
    }
#endif
