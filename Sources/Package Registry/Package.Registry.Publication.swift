public import IETF_RFC_3986
public import IETF_RFC_9110
public import Package

extension Package.Registry {

    public enum Publication: Hashable, Sendable {

        case published(at: IETF.RFC.`3986`.URI?)

        case accepted(at: IETF.RFC.`3986`.URI, retry: IETF.RFC.`9110`.Field.Value?)
    }
}
