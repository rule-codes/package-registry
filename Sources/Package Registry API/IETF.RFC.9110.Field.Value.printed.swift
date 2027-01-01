#if API
    import HTTP
    import HTTP_Router
    import IETF_RFC_9110

    extension IETF.RFC.`9110`.Field.Value {

        static func printed(_ text: String) throws(HTTP.Router.Error) -> Self {
            do {
                return try Self(text)
            } catch {
                throw .unprintable
            }
        }
    }
#endif
