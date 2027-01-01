public import Package

extension Package.Registry.Release {

    public struct Resources: Hashable, Sendable {

        public let elements: [Resource]

        public init(_ elements: [Resource]) throws(Error) {
            for (index, resource) in elements.enumerated()
            where elements[..<index].contains(where: { $0.name == resource.name && $0.type == resource.type }) {
                throw .repeated(resource.name)
            }
            self.elements = elements
        }
    }
}

extension Package.Registry.Release.Resources {

    public var archive: Package.Registry.Release.Resource? {
        elements.first { $0.name == Package.Registry.Release.Resource.archive }
    }
}
