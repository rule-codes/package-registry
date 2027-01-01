public import IETF_RFC_3986
public import IETF_RFC_9110
public import IETF_RFC_9457
public import Package
import Product_Macro

extension Package.Registry.Refusal {

    @Memberwise
    public struct Answer: Hashable, Sendable {

        public let status: IETF.RFC.`9110`.Status

        public let problem: IETF.RFC.`9457`.Problem

        @Default(nil)
        public let location: IETF.RFC.`3986`.URI?

        @Default(nil)
        public let retry: IETF.RFC.`9110`.Field.Value?
    }
}
