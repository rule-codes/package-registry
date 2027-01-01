public import Coder
public import JSON
public import Package

extension Package.Registry.Signature {

    @frozen public struct Format: Hashable, LosslessStringConvertible {

        public let description: String

        public init(_ name: String) {
            self.description = name
        }
    }
}

extension Package.Registry.Signature.Format {

    public static let cms = Self("cms-1.0.0")
}

extension Package.Registry.Signature.Format: JSON.Coded {

    @usableFromInline
    internal static func named(_ name: consuming String) throws(JSON.Error) -> Self { Self(name) }

    @usableFromInline
    internal static func name(_ format: borrowing Self) throws(JSON.Error) -> String { format.description }

    @inlinable
    public static var coder: Map<String, Self, JSON.Error>.Coder<JSON.String> {
        Map.Coder(upstream: JSON.String(), forward: named, backward: name)
    }
}
