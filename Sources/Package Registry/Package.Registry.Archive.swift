public import Byte
public import IETF_RFC_3230
public import IETF_RFC_6266
public import IETF_RFC_8288
public import Package
import Product_Macro
public import Version

extension Package.Registry {

    @Memberwise
    public struct Archive: Hashable, Sendable {

        public let content: [Byte]

        @Default(nil)
        public let filename: IETF.RFC.`6266`.Filename?

        @Default(nil)
        public let signature: Signature?

        @Default(nil)
        public let digest: IETF.RFC.`3230`.Digest?

        @Default([])
        public let links: [IETF.RFC.`8288`.Link]
    }
}

extension Package.Registry.Archive {

    public static func filename(of package: Package.Registry.Identifier, at version: Version.Semantic) -> IETF.RFC.`6266`.Filename {
        .init("\(package.name)-\(version).zip")
    }

    public func matches(_ checksum: Package.Registry.Checksum) -> Bool {
        Package.Registry.Checksum(of: content) == checksum
    }
}
