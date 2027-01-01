public import Package

extension Package.Registry {

    public struct Releases: Hashable, Sendable {

        public let entries: [Entry]

        public init(_ entries: [Entry]) {
            self.entries = entries
        }
    }
}
