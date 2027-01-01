public import IETF_RFC_3986
public import IETF_RFC_9110
public import JSON
public import Package

extension Package.Registry {

    public enum Progress: Hashable, Sendable {

        case processing(JSON?, retry: IETF.RFC.`9110`.Field.Value?)

        case published(at: IETF.RFC.`3986`.URI)
    }
}
