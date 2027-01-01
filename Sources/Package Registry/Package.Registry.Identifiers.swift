public import JSON
import JSON_Macros
public import Package

extension Package.Registry {

    @Coded
    public struct Identifiers: JSON.Coded, Hashable, Sendable {

        public let identifiers: [Identifier]

        public init(identifiers: [Identifier]) {
            self.identifiers = identifiers
        }
    }
}
