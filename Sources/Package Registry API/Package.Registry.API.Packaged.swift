#if API
    import Coder
    import HTTP
    import HTTP_Router
    import IETF_RFC_9110
    import Package_Registry
    import Parser
    import Serializer

    extension Package.Registry.API {

        struct Packaged: Hashable {

            let isLast: Bool

            init(isLast: Bool = false) {
                self.isLast = isLast
            }
        }
    }

    extension Package.Registry.API.Packaged: Parsing, Serializing, Coding {

        typealias Input = HTTP.Router.Request

        typealias Output = Package.Registry.Identifier

        typealias Buffer = HTTP.Router.Request

        typealias Failure = HTTP.Router.Error

        typealias Body = Never

        borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let scope = try HTTP.Segment.Value<String>().parse(&input)
            var name = try HTTP.Segment.Value<String>().parse(&input)
            if isLast, name.hasSuffix(".json") { name.removeLast(5) }
            do {
                return Package.Registry.Identifier(
                    scope: try Package.Registry.Scope(scope),
                    name: try Package.Registry.Name(name)
                )
            } catch {
                throw .mismatch
            }
        }

        borrowing func serialize(_ output: borrowing Output, into buffer: inout Buffer) throws(Failure) {
            try HTTP.Segment.Value<String>().serialize(output.scope.description, into: &buffer)
            try HTTP.Segment.Value<String>().serialize(output.name.description, into: &buffer)
        }
    }
#endif
