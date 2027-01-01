public import Package

extension Package.Registry.Manifest {

    @frozen public struct Variant: Hashable, LosslessStringConvertible {

        public let description: String

        public init?(_ text: String) {
            let numbers = text.split(separator: ".", omittingEmptySubsequences: false)
            guard
                numbers.count <= 3,
                numbers.allSatisfy({ !$0.isEmpty && $0.utf8.allSatisfy { (0x30...0x39).contains($0) } })
            else { return nil }
            self.description = text
        }
    }
}
