import Coder
import Coder_Macros
import IANA_Media_Types
public import IETF_RFC_6838
public import JSON
import JSON_IETF_RFC_6838
import JSON_Macros
public import Package
import Product_Macro

extension Package.Registry.Release {

    @Coded(nulls: .omitted)
    @Memberwise
    public struct Resource: JSON.Coded, Hashable, Sendable {

        public let name: String

        public let type: IETF.RFC.`6838`.MediaType

        public let checksum: Package.Registry.Checksum

        @Default(nil)
        @Named("signing")
        public let signature: Package.Registry.Signature?
    }
}

extension Package.Registry.Release.Resource {

    public static let archive = "source-archive"

    public init(archive checksum: Package.Registry.Checksum, signature: Package.Registry.Signature? = nil) {
        self.init(name: Self.archive, type: .zip, checksum: checksum, signature: signature)
    }
}
