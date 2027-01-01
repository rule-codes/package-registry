#if API
    import Byte
    public import HTTP
    public import HTTP_Router
    import IETF_RFC_6266
    import IETF_RFC_8288
    public import IETF_RFC_9110
    public import Package_Registry

    extension Package.Registry.Manifest: Package.Registry.Redirected {

        public init(reading response: inout HTTP.Router.Response) throws(HTTP.Router.Error) {
            let received = IETF.RFC.`6266`.ContentDisposition.filename(in: response.headers[.contentDisposition].first)
            self.init(
                content: response.content ?? [],
                filename: received.flatMap { Filename($0.name) } ?? Filename(),
                alternates: response.links.compactMap { Alternate($0) }
            )
        }

        public func write(into response: inout HTTP.Router.Response) throws(HTTP.Router.Error) {
            var links: [IETF.RFC.`8288`.Link] = []
            links.reserveCapacity(alternates.count)
            do throws(IETF.RFC.`8288`.Link.Parameter.Value.Error) {
                for alternate in alternates { links.append(try alternate.link) }
            } catch {
                throw .unprintable
            }
            response.set(content, as: .init(unchecked: "text/x-swift"))
            response.set(.contentDisposition, .init(contentDisposition: .attachment(filename: .init(filename.description))))
            response.links = links
        }
    }
#endif
