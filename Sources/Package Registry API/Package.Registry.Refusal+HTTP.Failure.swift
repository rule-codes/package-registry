#if API
    import Byte
    import Coder
    public import HTTP
    public import HTTP_Router
    public import HTTP_Router_Interface
    public import HTTP_Router_Reply
    import IETF_RFC_9110
    public import Package_Registry
    import Parser
    import Serializer
    import IETF_RFC_9457
    import JSON

    extension Package.Registry.Refusal: HTTP.Failure {

        public static func unreachable(_ error: any Swift::Error) -> Self { .unreachable }

        public static func unreadable(_ error: HTTP.Router.Error) -> Self { .unreadable }

        public static var refusal: HTTP.Reply.Cases<Self> {
            HTTP.Reply.versioned(
                reading: { status, response throws(HTTP.Router.Error) in
                    guard status.isClientError || status.isServerError else { throw .mismatch }
                    return .refused(
                        Answer(
                            status: status,
                            problem: problem(response.content ?? [], status),
                            location: try response.location(),
                            retry: response.headers[.retryAfter].first
                        )
                    )
                },
                writing: { refusal, response throws(HTTP.Router.Error) in
                    guard case .refused(let answer) = refusal else { throw .unprintable }
                    let content: [Byte]
                    do throws(JSON.Error) {
                        content = try IETF.RFC.`9457`.Problem.coder.serialize(answer.problem)
                    } catch {
                        throw .unprintable
                    }
                    response.status = answer.status
                    response.set(content, as: .init(unchecked: "application/problem+json"))
                    try response.locate(answer.location)
                    response.set(.retryAfter, answer.retry)
                }
            )
        }

        private static func problem(_ content: [Byte], _ status: HTTP.Status) -> IETF.RFC.`9457`.Problem {
            do throws(JSON.Error) {
                return try IETF.RFC.`9457`.Problem(jsonBytes: content)
            } catch {
                return IETF.RFC.`9457`.Problem(blank: status)
            }
        }
    }
#endif
