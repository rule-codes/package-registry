public import IETF_RFC_3986
public import IETF_RFC_8288
public import Package
import Product_Macro
public import Version

extension Package.Registry.Manifest {

    @Memberwise
    public struct Alternate: Hashable, Sendable {

        public let url: IETF.RFC.`3986`.URI

        public let filename: Filename

        public let tools: Version.Tools
    }
}

extension Package.Registry.Manifest.Alternate {

    private static let filename = name("filename")

    private static let tools = name("swift-tools-version")

    private static func name(_ text: StaticString) -> IETF.RFC.`8288`.Link.Parameter.Name {
        do throws(IETF.RFC.`8288`.Link.Parameter.Name.Error) {
            return try IETF.RFC.`8288`.Link.Parameter.Name("\(text)")
        } catch {
            preconditionFailure("\(error)")
        }
    }

    private static func value(_ name: IETF.RFC.`8288`.Link.Parameter.Name, of link: IETF.RFC.`8288`.Link) -> String? {
        link.parameters.first { $0.name == name }?.value?.description
    }

    public init?(_ link: IETF.RFC.`8288`.Link) {
        guard
            link.relations.contains(.alternate),
            let filename = Self.value(Self.filename, of: link).flatMap({ Package.Registry.Manifest.Filename($0) }),
            let tools = Self.value(Self.tools, of: link).flatMap({ Version.Tools(parsing: $0) })
        else { return nil }
        self.init(url: link.target, filename: filename, tools: tools)
    }

    public var link: IETF.RFC.`8288`.Link {
        get throws(IETF.RFC.`8288`.Link.Parameter.Value.Error) {
            IETF.RFC.`8288`.Link(
                url,
                relations: [.alternate],
                parameters: [
                    .init(name: Self.filename, value: try .init(filename.description)),
                    .init(name: Self.tools, value: try .init(tools.description)),
                ]
            )
        }
    }
}
