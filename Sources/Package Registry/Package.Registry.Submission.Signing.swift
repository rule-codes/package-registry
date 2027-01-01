public import Byte
public import Package
import Product_Macro

extension Package.Registry.Submission {

    @Memberwise
    public struct Signing: Hashable, Sendable {

        public let format: Package.Registry.Signature.Format

        public let archive: [Byte]

        @Default(nil)
        public let metadata: [Byte]?
    }
}
