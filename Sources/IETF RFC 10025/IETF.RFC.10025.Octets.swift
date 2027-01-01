import ASCII
import Byte

extension Swift.StringProtocol {

    var octets: [Byte] { utf8.map(Byte.init(bitPattern:)) }
}

extension Byte {

    var code: ASCII.Code? { bitPattern < 0x80 ? ASCII.Code(bitPattern) : nil }

    var isWhitespace: Bool { code == .sp || code == .htab }

    var isDigit: Bool { code?.isDigit ?? false }

    var lowercasedASCII: Byte { code.map { $0.lowercased().byte } ?? self }

    var isForbiddenInCookie: Bool { (code?.isControl ?? false) && code != .htab }
}

extension ArraySlice<Byte> {

    var trimmed: Self {
        var result = self
        while result.first?.isWhitespace == true { result = result.dropFirst() }
        while result.last?.isWhitespace == true { result = result.dropLast() }
        return result
    }

    var text: String { String(decoding: self, as: UTF8.self) }

    func hasPrefix(ignoringCase prefix: String) -> Bool {
        starts(with: prefix.octets) { $0.lowercasedASCII == $1.lowercasedASCII }
    }

    func equals(ignoringCase other: String) -> Bool {
        count == other.utf8.count && hasPrefix(ignoringCase: other)
    }
}
