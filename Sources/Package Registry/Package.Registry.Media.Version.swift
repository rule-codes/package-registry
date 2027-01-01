public import Cardinal
public import Package

extension Package.Registry.Media {

    @frozen public struct Version: Hashable {

        public let number: Cardinal

        public init(_ number: Cardinal) {
            self.number = number
        }
    }
}

extension Package.Registry.Media.Version {

    public static let one = Self(1)
}

extension Package.Registry.Media.Version: LosslessStringConvertible {

    public init?(_ text: String) {
        guard !text.isEmpty, text.utf8.allSatisfy({ (0x30...0x39).contains($0) }), let number = UInt(text) else { return nil }
        self.init(Cardinal(number))
    }

    public var description: String { "\(number)" }
}
