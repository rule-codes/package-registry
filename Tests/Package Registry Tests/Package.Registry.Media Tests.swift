import Package_Registry
import Testing

@Suite(.tags(.`section 3.5`))
struct `Package.Registry.Media Tests` {

    @Test(arguments: [
        "application/vnd.swift.registry", "application/vnd.swift.registry.v1", "application/vnd.swift.registry+json",
        "application/vnd.swift.registry.v1+json", "application/vnd.swift.registry.v1+zip", "application/vnd.swift.registry.v1+swift",
        "application/vnd.swift.registry.v2+json",
    ])
    func `a media type of the grammar is written back unchanged`(_ text: String) throws {
        #expect(try Package.Registry.Media(text).description == text)
    }

    @Test
    func `a media type names its version and its format`() throws {
        let type = try Package.Registry.Media("Application/Vnd.Swift.Registry.v1+ZIP")
        #expect(type == Package.Registry.Media(version: .one, format: .zip))
        #expect(Package.Registry.Media().version == .one)
    }

    @Test
    func `a text outside the grammar is refused with the part at fault`() {
        #expect(throws: Package.Registry.Media.Error.foreign("application/json")) { try Package.Registry.Media("application/json") }
        for text in ["application/vnd.swift.registry.v1+xml", "application/vnd.swift.registry+"] {
            #expect(throws: Package.Registry.Media.Error.format(text)) { try Package.Registry.Media(text) }
        }
        for text in ["application/vnd.swift.registry.v", "application/vnd.swift.registry.vx+json", "application/vnd.swift.registry1"] {
            #expect(throws: Package.Registry.Media.Error.version(text)) { try Package.Registry.Media(text) }
        }
    }
}
