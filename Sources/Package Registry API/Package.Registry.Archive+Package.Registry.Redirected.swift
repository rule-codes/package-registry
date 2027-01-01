#if API
    import Byte
    public import HTTP
    public import HTTP_Router
    import IETF_RFC_3230
    import IETF_RFC_6266
    import IETF_RFC_8288
    public import IETF_RFC_9110
    public import Package_Registry
    import IETF_RFC_4648

    extension Package.Registry.Archive: Package.Registry.Redirected {

        public init(reading response: inout HTTP.Router.Response) throws(HTTP.Router.Error) {
            guard let content = response.content else { throw .malformed }
            var signature: Package.Registry.Signature?
            if let text = response.headers[.signature].first?.text {
                guard let format = response.headers[.signatureFormat].first?.text else { throw .malformed }
                do throws(IETF.RFC.`4648`.Base64.Bytes.Error) {
                    signature = .init(content: try .init(text), format: .init(format))
                } catch {
                    throw .malformed
                }
            }
            var digest: IETF.RFC.`3230`.Digest?
            let lines = response.headers[.digest]
            if !lines.isEmpty {
                do throws(IETF.RFC.`3230`.Error) {
                    digest = try .init(lines)
                } catch {
                    throw .malformed
                }
            }
            self.init(
                content: content,
                filename: IETF.RFC.`6266`.ContentDisposition.name(in: response.headers[.contentDisposition].first),
                signature: signature,
                digest: digest,
                links: response.links
            )
        }

        public func write(into response: inout HTTP.Router.Response) throws(HTTP.Router.Error) {
            response.set(content, as: .init(unchecked: "application/zip"))
            if let filename {
                response.set(.contentDisposition, .init(contentDisposition: .attachment(filename: .init(filename))))
            }
            if let value = digest?.value {
                response.set(.digest, value)
            }
            if let signature {
                response.set(.signatureFormat, try .printed(signature.format.description))
                response.set(.signature, try .printed(signature.content.text))
            }
            response.links = links
        }
    }
#endif
