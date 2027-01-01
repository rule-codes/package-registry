public import IETF_RFC_3986
public import Package

extension Package.Registry {

    public enum Redirectable<Value> {

        case here(Value)

        case elsewhere(IETF.RFC.`3986`.URI)
    }
}

extension Package.Registry.Redirectable: Equatable where Value: Equatable {}
extension Package.Registry.Redirectable: Hashable where Value: Hashable {}
extension Package.Registry.Redirectable: Sendable where Value: Sendable {}
