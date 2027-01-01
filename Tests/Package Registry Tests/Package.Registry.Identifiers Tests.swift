import JSON
import Package_Registry
import Testing

@Suite(.tags(.`section 4.5`))
struct `Package.Registry.Identifiers Tests` {

    @Test
    func `the example of the document is written back unchanged`() throws {
        let text = #"{"identifiers":["mona.LinkedList"]}"#
        let identifiers = try Package.Registry.Identifiers(jsonString: text)
        #expect(try identifiers == .init(identifiers: [.init("mona.LinkedList")]))
        #expect(try identifiers.json == JSON(jsonString: text))
    }
}
