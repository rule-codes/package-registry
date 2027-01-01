public import IETF_RFC_8288

extension IETF.RFC.`8288`.Link.Relation {

    private static func relation(_ name: StaticString) -> Self {
        do throws(Error) {
            return try Self("\(name)")
        } catch {
            preconditionFailure("\(error)")
        }
    }

    public static let latest = relation("latest-version")

    public static let successor = relation("successor-version")

    public static let predecessor = relation("predecessor-version")

    public static let canonical = relation("canonical")

    public static let alternate = relation("alternate")

    public static let duplicate = relation("duplicate")

    public static let payment = relation("payment")

    public static let first = relation("first")

    public static let last = relation("last")

    public static let previous = relation("prev")
}
