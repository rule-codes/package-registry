public import IETF_RFC_9110
import IETF_RFC_9457
public import Package

extension Package.Registry {

    public enum Refusal: Swift::Error, Hashable {

        case refused(Answer)

        case unreachable

        case unreadable
    }
}

extension Package.Registry.Refusal {

    public static func refused(_ status: IETF.RFC.`9110`.Status, _ detail: String) -> Self {
        .refused(Answer(status: status, problem: IETF.RFC.`9457`.Problem(detail: detail)))
    }
}
