public import Package

extension Package.Registry.Scope {

    @frozen public enum Error: Swift::Error, Hashable {
        case invalid(String)
    }
}
