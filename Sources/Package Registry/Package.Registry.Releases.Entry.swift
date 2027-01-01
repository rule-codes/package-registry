public import Coder
public import IETF_RFC_3986
public import IETF_RFC_9457
public import Package
import Product_Macro
public import Version

extension Package.Registry.Releases {

    @Memberwise
    public struct Entry: Hashable, Sendable {

        public let version: Version.Semantic

        @Default(nil)
        public let url: Coder.Text<IETF.RFC.`3986`.URI>?

        @Default(nil)
        public let problem: IETF.RFC.`9457`.Problem?
    }
}

extension Package.Registry.Releases.Entry {

    public var isAvailable: Bool { problem == nil }
}
