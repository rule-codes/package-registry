import Coder
import Email
import IETF_RFC_3339
import IETF_RFC_3986
import JSON
import Package_Registry
import Testing

@Suite(.tags(.`section 4.6.2`, .`section B`))
struct `Package.Registry.Metadata Tests` {

    private static let every = """
        {"description":"One thing links to another.",\
        "repositoryURLs":["https://github.com/mona/LinkedList","git@github.com:mona/LinkedList.git"],\
        "licenseURL":"https://www.apache.org/licenses/LICENSE-2.0",\
        "author":{"name":"Mona Lisa Octocat","email":"mona@example.com","description":"An octocat.",\
        "organization":{"name":"GitHub","email":"info@example.com","description":"A forge.","url":"https://example.com"},\
        "url":"https://example.com/mona"},\
        "readmeURL":"https://example.com/README.md","originalPublicationTime":"2023-02-16T04:00:00.000Z"}
        """

    @Test(arguments: [
        #"{"description":"One thing links to another.","repositoryURLs":["https://github.com/mona/LinkedList"],"licenseURL":"https://www.apache.org/licenses/LICENSE-2.0","author":{"name":"Mona Lisa Octocat"}}"#,
        #"{"repositoryURLs":[]}"#,
        "{}",
        #"{"keywords":["list"],"stars":{"count":3}}"#,
        #"{"author":{"name":"Mona","organization":{"name":"GitHub","size":1},"team":"blue"}}"#,
        every,
    ])
    func `a document is written back unchanged`(_ text: String) throws {
        #expect(try Package.Registry.Metadata(jsonString: text).json == JSON(jsonString: text))
    }

    @Test
    func `each property of the schema has its meaning`() throws {
        let metadata = try Package.Registry.Metadata(jsonString: Self.every)
        #expect(metadata.author?.name == "Mona Lisa Octocat")
        #expect(metadata.author?.email?.value != nil)
        #expect(metadata.author?.organization?.url?.value?.value == "https://example.com")
        #expect(metadata.licenseURL?.value != nil)
        #expect(metadata.originalPublicationTime?.value != nil)
        #expect(metadata.readmeURL?.value != nil)
        #expect(metadata.repositoryURLs?.count == 2)
        #expect(metadata.additional.isEmpty)
    }

    @Test(arguments: [#"{"author":{}}"#, #"{"author":{"name":"a","organization":{}}}"#, #"{"repositoryURLs":"a"}"#, "[]", "{"])
    func `a document outside the schema is refused`(_ text: String) {
        #expect(throws: JSON.Error.self) { try Package.Registry.Metadata(jsonString: text) }
    }
}
