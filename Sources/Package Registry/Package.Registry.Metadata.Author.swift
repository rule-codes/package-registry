public import Coder
public import Email
import Email_JSON
public import IETF_RFC_3986
public import JSON
import JSON_IETF_RFC_3986
import JSON_Macros
public import Package
import Product_Macro

extension Package.Registry.Metadata {

    @Coded(nulls: .omitted)
    @Memberwise
    public struct Author: JSON.Coded, Hashable, Sendable {

        public let name: String

        @Default(nil)
        public let email: Coder::Coder.Text<Email.Address>?

        @Default(nil)
        public let description: String?

        @Default(nil)
        public let organization: Organization?

        @Default(nil)
        public let url: Coder::Coder.Text<IETF.RFC.`3986`.URI>?

        @Rest
        @Default([String: JSON]())
        public let additional: [String: JSON]
    }
}
