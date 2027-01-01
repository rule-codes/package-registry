public import Coder
public import JSON
import JSON_Version
public import Package
import Version

extension Package.Registry.Releases: JSON.Coded {

    @usableFromInline
    internal static func read(_ json: consuming JSON) throws(JSON.Error) -> Self {
        let json = copy json
        guard let releases = json["releases"].object else {
            throw .typeMismatch(expected: "object of releases", got: json["releases"].serialize())
        }
        var entries: [Entry] = []
        entries.reserveCapacity(releases.count)
        for (key, value) in releases {
            let wire = try Entry.Wire(json: value)
            entries.append(Entry(version: try Version.Semantic(json: .string(key)), url: wire.url, problem: wire.problem))
        }
        return Self(entries)
    }

    @usableFromInline
    internal static func write(_ releases: borrowing Self) throws(JSON.Error) -> JSON {
        let entries = copy releases
        var members: [(String, JSON)] = []
        members.reserveCapacity(entries.entries.count)
        for entry in entries.entries {
            members.append((entry.version.description, try Entry.Wire(url: entry.url, problem: entry.problem).json))
        }
        return .object([("releases", .object(members))])
    }

    @inlinable
    public static var coder: Map<JSON, Self, JSON.Error>.Coder<JSON.Tree> {
        Map.Coder(upstream: JSON.coder, forward: read, backward: write)
    }
}
