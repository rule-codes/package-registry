public import Coder
public import IETF_RFC_3339
public import IETF_RFC_3986
public import JSON
import JSON_IETF_RFC_3339
import JSON_IETF_RFC_3986
import JSON_Macros
public import Package
import Product_Macro

extension Package.Registry {

    @Coded(nulls: .omitted)
    @Memberwise
    public struct Metadata: JSON.Coded, Hashable, Sendable {

        @Default(nil)
        public let description: String?

        @Default(nil)
        public let repositoryURLs: [String]?

        @Default(nil)
        public let licenseURL: Coder::Coder.Text<IETF.RFC.`3986`.URI>?

        @Default(nil)
        public let author: Author?

        @Default(nil)
        public let readmeURL: Coder::Coder.Text<IETF.RFC.`3986`.URI>?

        @Default(nil)
        public let originalPublicationTime: Coder::Coder.Text<IETF.RFC.`3339`.DateTime>?

        @Rest
        @Default([String: JSON]())
        public let additional: [String: JSON]
    }
}
