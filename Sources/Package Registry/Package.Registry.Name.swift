import ASCII
import Byte
public import Package

extension Package.Registry {

    @frozen public struct Name {

        public let text: String

        public init(_ text: some StringProtocol) throws(Error) {
            let text = String(text)
            guard text.utf8.count <= 100, Package.Registry.isSpelled(text, joiners: [.ascii.hyphen, .ascii.underscore]) else {
                throw .invalid(text)
            }
            self.text = text
        }
    }
}

extension Package.Registry.Name: Hashable {

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.text.lowercased() == rhs.text.lowercased()
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(text.lowercased())
    }
}

extension Package.Registry.Name: CustomStringConvertible {

    public var description: String { text }
}
