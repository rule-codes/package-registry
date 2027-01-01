import IETF_RFC_9110
import IETF_RFC_9457
import JSON
import Package_Registry
import Testing
import Version

@Suite(.tags(.`section 4.1`))
struct `Package.Registry.Releases Tests` {

    private static let example = """
        {"releases":{"1.1.1":{"url":"https://packages.example.com/mona/LinkedList/1.1.1"},\
        "1.1.0":{"url":"https://packages.example.com/mona/LinkedList/1.1.0",\
        "problem":{"title":"Gone","status":410,"detail":"this release was removed from the registry"}},\
        "1.0.0":{"url":"https://packages.example.com/mona/LinkedList/1.0.0"}}}
        """

    @Test
    func `the example of the document is written back unchanged`() throws {
        let releases = try Package.Registry.Releases(jsonString: Self.example)
        #expect(releases.entries.map(\.version.description) == ["1.1.1", "1.1.0", "1.0.0"])
        #expect(releases.entries.map(\.isAvailable) == [true, false, true])
        #expect(releases.entries[1].problem?.status?.code == 410)
        #expect(try releases.json == JSON(jsonString: Self.example))
    }

    @Test(arguments: [#"{"releases":{}}"#, #"{"releases":{"1.0.0+a":{},"1.0.0+b":{}}}"#])
    func `a release needs no address, and builds stay apart`(_ text: String) throws {
        #expect(try Package.Registry.Releases(jsonString: text).json == JSON(jsonString: text))
    }

    @Test(arguments: ["{}", #"{"releases":[]}"#, #"{"releases":{"one":{}}}"#, #"{"releases":{"1.0.0":1}}"#])
    func `a document that lists no releases is refused`(_ text: String) {
        #expect(throws: JSON.Error.self) { try Package.Registry.Releases(jsonString: text) }
    }
}
