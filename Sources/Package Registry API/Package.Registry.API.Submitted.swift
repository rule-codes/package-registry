#if API
    import Coder
    import HTTP
    import HTTP_Router
    import IETF_RFC_9110
    import Package_Registry
    import Parser
    import Serializer
    import Byte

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
            let parts = try HTTP.Body.Coded(Package.Registry.Submission.Parts()).parse(&input)
            guard let archive = parts[.archive] else { throw .malformed }
            guard let signature = parts[.archiveSignature] else {
                return Package.Registry.Submission(archive: archive, metadata: parts[.metadata])
            }
            guard let format else {
                throw .refused(.init(.header(HTTP.Field.Name.signatureFormat.description), expected: "a signature format"))
            }
            return Package.Registry.Submission(
                archive: archive,
                metadata: parts[.metadata],
                signing: .init(format: format, archive: signature, metadata: parts[.metadataSignature])
            )
        }

        borrowing func serialize(_ output: borrowing Output, into buffer: inout Buffer) throws(Failure) {
            var parts: [Package.Registry.Submission.Part: [Byte]] = [.archive: output.archive]
            parts[.metadata] = output.metadata
            if let signing = output.signing {
                parts[.archiveSignature] = signing.archive
                parts[.metadataSignature] = signing.metadata
                buffer.headers.remove(.signatureFormat)
                buffer.headers.append(HTTP.Field(name: .signatureFormat, value: try .printed(signing.format.description)))
            }
            try HTTP.Body.Coded(Package.Registry.Submission.Parts()).serialize(parts, into: &buffer)
        }
    }
#endif
