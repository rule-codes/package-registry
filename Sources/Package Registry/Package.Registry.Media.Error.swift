public import Package

extension Package.Registry.Media {

    @frozen public enum Error: Swift::Error, Hashable {
        case foreign(String)
        case format(String)
        case version(String)
    }
}
