public import Package
import Product_Macro

extension Package.Registry {

    @Memberwise
    @frozen public struct Identifier: Hashable {

        public let scope: Scope

        public let name: Name
    }
}

extension Package.Registry.Identifier {

    public init(_ text: some StringProtocol) throws(Error) {
        guard let dot = text.firstIndex(of: ".") else {
            throw .unseparated(String(text))
        }
        do throws(Package.Registry.Scope.Error) {
            self.scope = try Package.Registry.Scope(text[..<dot])
        } catch {
            throw .scope(error)
        }
        do throws(Package.Registry.Name.Error) {
            self.name = try Package.Registry.Name(text[text.index(after: dot)...])
        } catch {
            throw .name(error)
        }
    }
}

extension Package.Registry.Identifier: CustomStringConvertible {

    public var description: String { "\(scope).\(name)" }
}
