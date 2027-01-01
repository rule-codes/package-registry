import ASCII
import Byte
import Package

extension Package.Registry {

    static func isSpelled(_ text: String, joiners: [Byte]) -> Bool {
        var isJoined = false
        for byte in text.utf8.lazy.map(Byte.init(bitPattern:)) {
            if ASCII.Classification.isAlphanumeric(byte) {
                isJoined = true
            } else if isJoined, joiners.contains(byte) {
                isJoined = false
            } else {
                return false
            }
        }
        return isJoined
    }
}
