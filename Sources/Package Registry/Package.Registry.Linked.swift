public import IETF_RFC_3986
public import IETF_RFC_8288
public import Package

extension Package.Registry {

    public struct Linked<Value> {

        public let value: Value

        public let links: [IETF.RFC.`8288`.Link]

        public init(_ value: Value, links: [IETF.RFC.`8288`.Link] = []) {
            self.value = value
            self.links = links
        }
    }
}

extension Package.Registry.Linked: Equatable where Value: Equatable {}
extension Package.Registry.Linked: Hashable where Value: Hashable {}
extension Package.Registry.Linked: Sendable where Value: Sendable {}

extension Package.Registry.Linked {

    public func target(of relation: IETF.RFC.`8288`.Link.Relation) -> IETF.RFC.`3986`.URI? {
        links.first { $0.relations.contains(relation) }?.target
    }
}
