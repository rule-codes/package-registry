public import Package

extension Package.Registry {

    @frozen public struct Media: Hashable {

        public let version: Version?

        public let format: Format?

        public init(version: Version? = .one, format: Format? = nil) {
            self.version = version
            self.format = format
        }
    }
}

extension Package.Registry.Media {

    static let prefix = "application/vnd.swift.registry"

    public init(_ text: some StringProtocol) throws(Error) {
        let whole = String(text)
        let text = whole.lowercased()
        guard text.hasPrefix(Self.prefix) else { throw .foreign(whole) }
        let rest = text.dropFirst(Self.prefix.count)
        let parts = rest.split(separator: "+", maxSplits: 1, omittingEmptySubsequences: false)
        let format = parts.dropFirst().first
        self.format = format.flatMap { Format(rawValue: String($0)) }
        guard (format == nil) == (self.format == nil) else { throw .format(whole) }
        guard let version = parts.first, !version.isEmpty else {
            self.version = nil
            return
        }
        guard version.hasPrefix(".v"), let number = Version(String(version.dropFirst(2))) else { throw .version(whole) }
        self.version = number
    }
}

extension Package.Registry.Media: CustomStringConvertible {

    public var description: String {
        var text = Self.prefix
        if let version { text += ".v\(version)" }
        if let format { text += "+\(format)" }
        return text
    }
}
