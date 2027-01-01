public import Package

extension Package.Registry.Name {

    @frozen public enum Error: Swift::Error, Hashable {
        case invalid(String)
    }
}
