public import Coder
public import JSON
public import Package

extension Package.Registry.Identifier: JSON.Coded {

    @usableFromInline
    internal static func validated(_ text: consuming String) throws(JSON.Error) -> Package.Registry.Identifier {
        do throws(Error) {
            return try Package.Registry.Identifier(copy text)
        } catch {
            throw .typeMismatch(expected: "package identifier", got: "\"\(text)\"")
        }
    }

    @usableFromInline
    internal static func text(_ identifier: borrowing Package.Registry.Identifier) throws(JSON.Error) -> String {
        identifier.description
    }

    @inlinable
    public static var coder: Map<String, Package.Registry.Identifier, JSON.Error>.Coder<JSON.String> {
        Map.Coder(upstream: JSON.String(), forward: validated, backward: text)
    }
}
