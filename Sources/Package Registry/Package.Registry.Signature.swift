import Coder
import Coder_Macros
public import IETF_RFC_4648
public import JSON
import JSON_IETF_RFC_4648
import JSON_Macros
public import Package
import Product_Macro

extension Package.Registry {

    @Coded
    @Memberwise
    public struct Signature: JSON.Coded, Hashable, Sendable {

        @Named("signatureBase64Encoded")
        public let content: IETF.RFC.`4648`.Base64.Bytes

        @Named("signatureFormat")
        public let format: Format
    }
}
