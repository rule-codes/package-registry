public import Byte
public import Package
import Product_Macro

extension Package.Registry {

    @Memberwise
    public struct Manifest: Hashable, Sendable {

        public let content: [Byte]

        @Default(Filename())
        public let filename: Filename

        @Default([])
        public let alternates: [Alternate]
    }
}
