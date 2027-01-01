#if API
    import Coder
    import Git
    import HTTP
    import HTTP_Router
    import IETF_RFC_9110
    import Package_Registry
    import Parser
    import Serializer

    extension Package.Registry.API {

        struct Located: Hashable {

        }
    }

    extension Package.Registry.API.Located: Parsing, Serializing, Coding {

        typealias Input = HTTP.Router.Request

        typealias Output = Git.Remote.Location

        typealias Buffer = HTTP.Router.Request

        typealias Failure = HTTP.Router.Error

        typealias Body = Never

        borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let refusal = HTTP.Router.Error.refused(.init(.query("url"), expected: "a URL"))
            let text: String
            do throws(HTTP.Router.Error) {
                text = try HTTP.Query.Field<String>("url").parse(&input)
            } catch .mismatch {
                throw refusal
            }
            do throws(Git.Remote.Location.Error) {
                return try .init(text)
            } catch {
                throw refusal
            }
        }

        borrowing func serialize(_ output: borrowing Output, into buffer: inout Buffer) throws(Failure) {
            try HTTP.Query.Field<String>("url").serialize(output.description, into: &buffer)
        }
    }
#endif
