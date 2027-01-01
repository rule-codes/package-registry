import Package_Registry
import Testing

@Suite(.tags(.`section 3.6.2`))
struct `Package.Registry.Name Tests` {

    @Test(arguments: ["LinkedList", "a", "a-b_c", "swift-nio", String(repeating: "a", count: 100)])
    func `a valid spelling is kept as written`(_ text: String) throws {
        #expect(try Package.Registry.Name(text).description == text)
    }

    @Test(arguments: ["", "-a", "_a", "a-", "a_", "a--b", "a__b", "a-_b", "a.b", "a/b", "é", String(repeating: "a", count: 101)])
    func `an invalid spelling is refused`(_ text: String) {
        #expect(throws: Package.Registry.Name.Error.invalid(text)) { try Package.Registry.Name(text) }
    }

    @Test
    func `case does not tell two apart`() throws {
        #expect(try Set(["LinkedList", "LINKEDLIST"].map { try Package.Registry.Name($0) }).count == 1)
    }
}
