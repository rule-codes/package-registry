public import Coder
public import JSON
public import Package

extension Package.Registry.Release.Resources: JSON.Coded {

    @usableFromInline
    internal static func validated(
        _ elements: consuming [Package.Registry.Release.Resource]
    ) throws(JSON.Error) -> Self {
        do throws(Error) {
            return try Self(elements)
        } catch {
            throw .typeMismatch(expected: "resources that differ in name or type", got: "\(error)")
        }
    }

    @usableFromInline
    internal static func elements(_ resources: borrowing Self) throws(JSON.Error) -> [Package.Registry.Release.Resource] {
        resources.elements
    }

    @inlinable
    public static var coder: Map<[Package.Registry.Release.Resource], Self, JSON.Error>.Coder<[Package.Registry.Release.Resource].Codec> {
        Map.Coder(upstream: [Package.Registry.Release.Resource].coder, forward: validated, backward: elements)
    }
}
