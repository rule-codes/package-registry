import ASCII
import Byte
public import Package

extension Package.Registry {

    @frozen public struct Scope {

        public let text: String

        public init(_ text: some StringProtocol) throws(Error) {
            let text = String(text)
            guard text.utf8.count <= 39, Package.Registry.isSpelled(text, joiners: [.ascii.hyphen]) else {
                throw .invalid(text)
            }
            self.text = text
        }
    }
}

extension Package.Registry.Scope: Hashable {

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.text.lowercased() == rhs.text.lowercased()
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(text.lowercased())
    }
}

extension Package.Registry.Scope: CustomStringConvertible {

    public var description: String { text }
}
