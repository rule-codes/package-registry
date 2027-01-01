#if API
    import IETF_RFC_9110

    extension IETF.RFC.`9110`.Field.Name {

        static let contentVersion = Self(unchecked: "Content-Version")

        static let contentDisposition = Self(unchecked: "Content-Disposition")

        static let link = Self(unchecked: "Link")

        static let retryAfter = Self(unchecked: "Retry-After")

        static let signature = Self(unchecked: "X-Swift-Package-Signature")

        static let signatureFormat = Self(unchecked: "X-Swift-Package-Signature-Format")
    }
#endif
