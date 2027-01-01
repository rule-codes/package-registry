import JSON
import Package_Registry
import Testing

@Suite(.tags(.`section 3.6`))
struct `Package.Registry.Identifier Tests` {

    @Test
    func `an identifier is its scope, a dot and its name`() throws {
        let identifier = try Package.Registry.Identifier("mona.LinkedList")
        #expect(identifier.scope.text == "mona")
        #expect(identifier.name.text == "LinkedList")
        #expect(identifier.description == "mona.LinkedList")
        #expect(try identifier == Package.Registry.Identifier("MONA.linkedlist"))
    }

    @Test
    func `a text that is no identifier is refused with the part at fault`() {
        #expect(throws: Package.Registry.Identifier.Error.unseparated("LinkedList")) {
            try Package.Registry.Identifier("LinkedList")
        }
        #expect(throws: Package.Registry.Identifier.Error.scope(.invalid(""))) {
            try Package.Registry.Identifier(".LinkedList")
        }
        #expect(throws: Package.Registry.Identifier.Error.name(.invalid("Linked.List"))) {
            try Package.Registry.Identifier("mona.Linked.List")
        }
    }

    @Test
    func `an identifier is a string in JSON`() throws {
        let identifier = try Package.Registry.Identifier(jsonString: #""mona.LinkedList""#)
        #expect(try identifier.json == .string("mona.LinkedList"))
        #expect(throws: JSON.Error.self) { try Package.Registry.Identifier(jsonString: #""mona""#) }
    }
}
