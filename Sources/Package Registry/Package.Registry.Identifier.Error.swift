public import Package

extension Package.Registry.Identifier {

    @frozen public enum Error: Swift::Error, Hashable {
        case unseparated(String)
        case scope(Package.Registry.Scope.Error)
        case name(Package.Registry.Name.Error)
    }
}
