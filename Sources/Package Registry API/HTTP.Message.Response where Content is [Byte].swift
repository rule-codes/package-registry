#if API
    import Byte
    import Cardinal
    import HTTP
    import HTTP_Router
    import IETF_RFC_3986
    import IETF_RFC_8288
    import IETF_RFC_9110

    extension HTTP.Message.Response where Content == [Byte] {

        mutating func set(_ name: HTTP.Field.Name, _ value: HTTP.Field.Value?) {
            headers.remove(name)
            if let value { headers.append(HTTP.Field(name: name, value: value)) }
        }

        mutating func set(_ content: [Byte], as type: HTTP.Field.Value) {
            set(.contentType, type)
            set(.contentLength, HTTP.Field.Value(contentLength: .init(Cardinal(UInt(content.count)))))
            self.content = content
        }

        var links: [IETF.RFC.`8288`.Link] {
            get { IETF.RFC.`8288`.Link.Parse().readable(headers) }
            set { set(.link, newValue.isEmpty ? nil : HTTP.Field.Value(links: newValue)) }
        }

        func location() throws(HTTP.Router.Error) -> IETF.RFC.`3986`.URI? {
            guard let value = headers[.location].first else { return nil }
            do throws(IETF.RFC.`3986`.Error) {
                return try IETF.RFC.`3986`.URI(value.text)
            } catch {
                throw .malformed
            }
        }

        mutating func locate(_ uri: IETF.RFC.`3986`.URI?) throws(HTTP.Router.Error) {
            guard let uri else { return }
            set(.location, try .printed(uri.value))
        }
    }
#endif
