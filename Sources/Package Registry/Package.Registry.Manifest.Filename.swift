public import Package

extension Package.Registry.Manifest {

    @frozen public struct Filename: Hashable {

        public let variant: Variant?

        public init(_ variant: Variant? = nil) {
            self.variant = variant
        }
    }
}

extension Package.Registry.Manifest.Filename: LosslessStringConvertible {

    public init?(_ text: String) {
        guard text != "Package.swift" else {
            self.init()
            return
        }
        let (start, end) = ("Package@swift-", ".swift")
        guard
            text.hasPrefix(start), text.hasSuffix(end), text.utf8.count > start.utf8.count + end.utf8.count,
            let variant = Package.Registry.Manifest.Variant(String(text.dropFirst(start.count).dropLast(end.count)))
        else { return nil }
        self.init(variant)
    }

    public var description: String {
        variant.map { "Package@swift-\($0).swift" } ?? "Package.swift"
    }
}
