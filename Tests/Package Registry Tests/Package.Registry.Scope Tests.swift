import Package_Registry
import Testing

@Suite(.tags(.`section 3.6.1`))
struct `Package.Registry.Scope Tests` {

    @Test(arguments: ["mona", "a", "A1-b2", "1", "x-y-z", String(repeating: "a", count: 39)])
    func `a valid spelling is kept as written`(_ text: String) throws {
        #expect(try Package.Registry.Scope(text).description == text)
    }

    @Test(arguments: ["", "-a", "a-", "a--b", "a_b", "a.b", "a b", "é", String(repeating: "a", count: 40)])
    func `an invalid spelling is refused`(_ text: String) {
        #expect(throws: Package.Registry.Scope.Error.invalid(text)) { try Package.Registry.Scope(text) }
    }

    @Test
    func `case does not tell two apart`() throws {
        #expect(try Set(["mona", "MONA"].map { try Package.Registry.Scope($0) }).count == 1)
    }
}
