public import Package

extension Package.Registry.Media {

    public enum Format: String, Hashable, Sendable {
        case json
        case zip
        case swift
    }
}

extension Package.Registry.Media.Format: CustomStringConvertible {

    public var description: String { rawValue }
}
