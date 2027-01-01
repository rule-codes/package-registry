#if API
    import Byte
    import Coder
    import HTTP
    import HTTP_Router
    import IETF_RFC_2045
    import IETF_RFC_2046
    import IETF_RFC_2183
    import IETF_RFC_9110
    import Package_Registry
    import Parser
    import Serializer

    extension Package.Registry.Submission {

        struct Parts: Hashable {}
    }

    extension Package.Registry.Submission.Parts: HTTP.Body.Coder.`Protocol` {

        typealias Input = [Byte]

        typealias Output = [Package.Registry.Submission.Part: [Byte]]

        typealias Buffer = [Byte]

        typealias Failure = Package.Registry.Submission.Parts.Error

        typealias Body = Never

        static var contentType: HTTP.MediaType {
            HTTP.MediaType(type: .init(__unchecked: (), rawValue: "multipart"), subtype: .init(__unchecked: (), rawValue: "form-data"))
        }

        func parse(_ input: inout [Byte]) throws(Failure) -> Output { throw .boundary }

        func decode(_ input: inout [Byte], as mediaType: HTTP.MediaType) throws(Failure) -> Output {
            guard let text = mediaType.parameters.first(where: { $0.name.description.lowercased() == "boundary" })?.value else {
                throw .boundary
            }
            let multipart: IETF.RFC.`2046`.Multipart
            do {
                multipart = try IETF.RFC.`2046`.Multipart(binary: input, boundary: try .init(text), subtype: .formData)
            } catch {
                throw .malformed
            }
            var output: Output = [:]
            for part in multipart.parts {
                guard let name = part.headers.contentDisposition?.name?.value else { throw .malformed }
                let content = [Byte](part.content)
                guard let part = Package.Registry.Submission.Part(rawValue: name) else { continue }
                guard output[part] == nil else { throw .malformed }
                output[part] = content
            }
            input = []
            return output
        }

        func serialize(_ output: Output, into buffer: inout [Byte]) throws(Failure) {
            _ = try encode(output, into: &buffer)
        }

        func encode(_ output: Output, into buffer: inout [Byte]) throws(Failure) -> HTTP.MediaType {
            let boundary = IETF.RFC.`2046`.Boundary.random()
            for part in Package.Registry.Submission.Part.allCases {
                guard let content = output[part] else { continue }
                let headers: IETF.RFC.`2046`.BodyPart.Headers
                do {
                    headers = .init(
                        contentDisposition: .formData(name: try .init(part.rawValue)),
                        contentType: try .init(part.type),
                        contentTransferEncoding: .binary
                    )
                } catch {
                    throw .malformed
                }
                IETF.RFC.`2046`.Multipart.write(headers, content: content, boundary: boundary, into: &buffer)
            }
            IETF.RFC.`2046`.Multipart.close(boundary, into: &buffer)
            var mediaType = Self.contentType
            mediaType.parameters.append(.init(name: .init(__unchecked: (), rawValue: "boundary"), value: boundary.description))
            return mediaType
        }
    }
#endif
