#if API
    import Coder
    import HTTP
    import HTTP_Router
    import IETF_RFC_9110
    import Package_Registry
    import Parser
    import Serializer

    extension Package.Registry.API {

        struct Accepting: Hashable {

            let format: Package.Registry.Media.Format

            init(_ format: Package.Registry.Media.Format) {
                self.format = format
            }
        }
    }

    extension Package.Registry.API.Accepting: Parsing, Serializing, Coding {

        typealias Input = HTTP.Router.Request

        typealias Output = Void

        typealias Buffer = HTTP.Router.Request

        typealias Failure = HTTP.Router.Error

        typealias Body = Never

        borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let format = format
            let values = input.headers[.accept]
            guard !values.isEmpty else { return }
            let ranges: [String] = values.flatMap { value in
                value.text.split(separator: ",").map { range in
                    String(range.prefix { $0 != ";" }.filter { $0 != " " && $0 != "\t" })
                }
            }
            guard ranges.contains(where: { Self.admits($0, as: format) }) else {
                throw .refused(.init(.header("Accept"), expected: "\(Package.Registry.Media(format: format))"))
            }
            input.headers.remove(.accept)
        }

        borrowing func serialize(_ output: borrowing Output, into buffer: inout Buffer) throws(Failure) {
            buffer.headers.remove(.accept)
            buffer.headers.append(HTTP.Field(name: .accept, value: .init(unchecked: "\(Package.Registry.Media(format: format))")))
        }
    }

    extension Package.Registry.API.Accepting {

        private static func admits(_ range: String, as format: Package.Registry.Media.Format) -> Bool {
            guard range != "*/*", range != "application/*" else { return true }
            do throws(Package.Registry.Media.Error) {
                let type = try Package.Registry.Media(range)
                return (type.version ?? .one) == .one && (type.format ?? format) == format
            } catch {
                return false
            }
        }
    }
#endif
