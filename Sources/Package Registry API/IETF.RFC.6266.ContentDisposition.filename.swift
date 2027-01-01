#if API
    import IETF_RFC_6266
    import IETF_RFC_9110

    extension IETF.RFC.`6266`.ContentDisposition {

        static func filename(in value: IETF.RFC.`9110`.Field.Value?) -> IETF.RFC.`6266`.Filename? {
            guard let value else { return nil }
            do throws(Error) {
                return try Self(value).filename
            } catch {
                return nil
            }
        }
    }
#endif
