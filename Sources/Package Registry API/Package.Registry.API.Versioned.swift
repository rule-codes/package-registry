#if API
    import Coder
    import HTTP
    import HTTP_Router
    import IETF_RFC_9110
    import Package_Registry
    import Parser
    import Serializer
    import Version

    extension Package.Registry.API {

        struct Versioned: Hashable {

            let format: Package.Registry.Media.Format?

            init(_ format: Package.Registry.Media.Format? = nil) {
                self.format = format
            }
        }
    }

    extension Package.Registry.API.Versioned: Parsing, Serializing, Coding {

        typealias Input = HTTP.Router.Request

        typealias Output = Version.Semantic

        typealias Buffer = HTTP.Router.Request

        typealias Failure = HTTP.Router.Error

        typealias Body = Never

        borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            var text = try HTTP.Segment.Value<String>(ending: format == .zip ? ".zip" : "").parse(&input)
            if format == .json {
                guard !text.hasSuffix(".zip") else { throw .mismatch }
                if text.hasSuffix(".json") { text.removeLast(5) }
            }
            guard let version = Version.Semantic(parsing: text) else { throw .mismatch }
            return version
        }

        borrowing func serialize(_ output: borrowing Output, into buffer: inout Buffer) throws(Failure) {
            let text = output.description
            let ending =
                switch format {
                case .zip: ".zip"
                case .json where text.hasSuffix(".zip") || text.hasSuffix(".json"): ".json"
                default: ""
                }
            try HTTP.Segment.Value<String>(ending: ending).serialize(text, into: &buffer)
        }
    }
#endif
