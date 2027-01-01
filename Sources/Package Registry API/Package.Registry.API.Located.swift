#if API
    import Coder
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

        typealias Output = String

        typealias Buffer = HTTP.Router.Request

        typealias Failure = HTTP.Router.Error

        typealias Body = Never

        borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            do throws(HTTP.Router.Error) {
                return try HTTP.Query.Field<String>("url").parse(&input)
            } catch .mismatch {
                throw .refused(.init(.query("url"), expected: "a URL"))
            }
        }

        borrowing func serialize(_ output: borrowing Output, into buffer: inout Buffer) throws(Failure) {
            try HTTP.Query.Field<String>("url").serialize(output, into: &buffer)
        }
    }
#endif
