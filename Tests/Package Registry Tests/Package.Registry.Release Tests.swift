import Byte
import IETF_RFC_4648
import JSON
import Package_Registry
import Testing

@Suite
struct `Package.Registry.Release Tests` {

    private static let digest = "a2ac54cf25fbc1ad0028f03f0aa4b96833b83bb05a14e510892bb27dea4dc812"

    private static let bytes = [1, 2, 3].map { Byte(bitPattern: $0) }

    private static let signature = "l1TdTeIuGdNsO1FQ0ptD64F5nSSOsQ5WzhM6/7KsHRuLHfTsggnyIWr0DxMcBj5F40zfplwntXAgS0ynlqvlFw=="

    private static let resource = """
        {"name":"source-archive","type":"application/zip","checksum":"\(digest)",\
        "signing":{"signatureBase64Encoded":"\(signature)","signatureFormat":"cms-1.0.0"}}
        """

    private static func release(_ resources: String, _ rest: String = "") -> String {
        #"{"id":"mona.LinkedList","version":"1.1.1","resources":["# + resources + #"],"metadata":{"stars":1}"# + rest + "}"
    }

    @Test(.tags(.`section 4.2`, .`section 4.2.1`, .`section 4.2.2`))
    func `the example of the document is written back unchanged`() throws {
        let text = Self.release(Self.resource, #","publishedAt":"2023-02-16T04:00:00.000Z""#)
        let release = try Package.Registry.Release(jsonString: text)
        #expect(release.package.description == "mona.LinkedList")
        #expect(release.published?.value != nil)
        #expect(release.metadata.additional == ["stars": 1])
        #expect(release.resources.archive?.checksum.description == Self.digest)
        #expect(release.resources.archive?.signature?.format == .cms)
        #expect(release.resources.archive?.signature?.content.text == Self.signature)
        #expect(try release.json == JSON(jsonString: text))
    }

    @Test(.tags(.`section 4.2`))
    func `the moment of publication and the signature may be absent`() throws {
        let text = Self.release(#"{"name":"source-archive","type":"application/zip","checksum":"\#(Self.digest)"}"#)
        let release = try Package.Registry.Release(jsonString: text)
        #expect(release.published == nil)
        #expect(release.resources.archive?.signature == nil)
        #expect(try release.json == JSON(jsonString: text))
    }

    @Test(.tags(.`section 4.2.1`))
    func `two resources of one name and type are refused`() {
        #expect(throws: JSON.Error.self) { try Package.Registry.Release(jsonString: Self.release(Self.resource + "," + Self.resource)) }
    }

    @Test(.tags(.`section 4.2.1`), arguments: ["", "a2", String(repeating: "g", count: 64), String(repeating: "a", count: 128)])
    func `a checksum is a SHA-256 digest in hexadecimal`(_ text: String) {
        #expect(Package.Registry.Checksum(text) == nil)
    }

    @Test(.tags(.`section 4.4.1`))
    func `an archive is checked against the checksum of its release`() throws {
        let archive = Package.Registry.Archive(content: Self.bytes)
        let checksum = Package.Registry.Checksum(of: Self.bytes)
        #expect(checksum.description == "039058c6f2c0cb492c533b0a4d14ef77cc0f78abccced5287d84a1a2011cfb81")
        #expect(archive.matches(checksum))
        #expect(!Package.Registry.Archive(content: [Byte](Self.bytes.dropLast())).matches(checksum))
    }
}
