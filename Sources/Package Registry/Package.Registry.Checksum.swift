public import Byte
public import NIST_FIPS_180
public import Package

extension Package.Registry {

    public struct Checksum: Hashable, Sendable {

        public let digest: NIST.FIPS.`180`.Digest

        public init(of content: [Byte]) {
            self.digest = NIST.FIPS.`180`.SHA256.digest(content)
        }

        public init?(_ digest: NIST.FIPS.`180`.Digest) {
            guard digest.count == 32 else { return nil }
            self.digest = digest
        }
    }
}

extension Package.Registry.Checksum: LosslessStringConvertible {

    public init?(_ text: String) {
        guard let digest = NIST.FIPS.`180`.Digest(hex: text) else { return nil }
        self.init(digest)
    }

    public var description: String { digest.hex }
}
