public import Byte
public import IETF_RFC_7240
public import JSON
public import Package
import Product_Macro

extension Package.Registry {

    @Memberwise
    public struct Submission: Hashable, Sendable {

        public let archive: [Byte]

        @Default(nil)
        public let metadata: [Byte]?

        @Default(nil)
        public let signing: Signing?

        @Default(nil)
        public let preference: IETF.RFC.`7240`.Prefer?
    }
}

extension Package.Registry.Submission {

    public func described() throws(JSON.Error) -> Package.Registry.Metadata? {
        guard let metadata else { return nil }
        return try Package.Registry.Metadata(jsonBytes: metadata)
    }
}
