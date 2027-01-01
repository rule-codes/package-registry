public import Package

extension Package.Registry.Release.Resources {

    @frozen public enum Error: Swift::Error, Hashable {
        case repeated(String)
    }
}
