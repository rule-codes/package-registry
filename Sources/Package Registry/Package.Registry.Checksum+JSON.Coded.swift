public import Coder
public import JSON
public import Package

extension Package.Registry.Checksum: JSON.Coded {

    @usableFromInline
    internal static func validated(_ text: consuming String) throws(JSON.Error) -> Self {
        guard let checksum = Self(copy text) else {
            throw .typeMismatch(expected: "SHA-256 digest in hexadecimal", got: "\"\(text)\"")
        }
        return checksum
    }

    @usableFromInline
    internal static func text(_ checksum: borrowing Self) throws(JSON.Error) -> String {
        checksum.description
    }

    @inlinable
    public static var coder: Map<String, Self, JSON.Error>.Coder<JSON.String> {
        Map.Coder(upstream: JSON.String(), forward: validated, backward: text)
    }
}
