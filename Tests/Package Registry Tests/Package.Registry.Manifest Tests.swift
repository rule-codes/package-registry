import IETF_RFC_8288
import IETF_RFC_9110
import Package_Registry
import Testing
import Version

@Suite(.tags(.`section 4.3`))
struct `Package.Registry.Manifest Tests` {

    private static let example = #"""
        <http://packages.example.com/mona/LinkedList/1.1.1/Package.swift?swift-version=4>; rel="alternate"; filename="Package@swift-4.swift"; swift-tools-version="4.0", \#
        <http://packages.example.com/mona/LinkedList/1.1.1/Package.swift?swift-version=4.2>; rel="alternate"; filename="Package@swift-4.2.swift"; swift-tools-version="4.2"
        """#

    @Test
    func `the links of the example are written back unchanged`() throws {
        let links = try IETF.RFC.`8288`.Link.Parse()(IETF.RFC.`9110`.Field.Value(Self.example))
        let alternates = links.compactMap { Package.Registry.Manifest.Alternate($0) }
        #expect(alternates.map(\.filename.variant?.description) == ["4", "4.2"])
        #expect(alternates.map(\.tools.description) == ["4.0", "4.2"])
        #expect(try IETF.RFC.`9110`.Field.Value(links: alternates.map { alternate throws in try alternate.link }).text == Self.example)
    }

    @Test(arguments: ["Package.swift", "Package@swift-4.swift", "Package@swift-5.9.swift", "Package@swift-5.10.1.swift"])
    func `a manifest's name is written back unchanged`(_ text: String) {
        #expect(Package.Registry.Manifest.Filename(text)?.description == text)
    }

    @Test(arguments: ["", "package.swift", "Package@swift-.swift", "Package@swift-5..swift", "Package@swift-1.2.3.4.swift", "Package@swift-a.swift", "Package@swift-5"])
    func `another name is no manifest`(_ text: String) {
        #expect(Package.Registry.Manifest.Filename(text) == nil)
    }

    @Test
    func `a link that is no other manifest is none`() throws {
        let links = try IETF.RFC.`8288`.Link.Parse()(IETF.RFC.`9110`.Field.Value(#"</a>; rel="canonical"; filename="Package.swift"; swift-tools-version="5.0", </b>; rel="alternate""#))
        #expect(links.allSatisfy { Package.Registry.Manifest.Alternate($0) == nil })
    }
}
