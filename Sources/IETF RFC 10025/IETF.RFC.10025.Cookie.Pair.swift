import ASCII
import Byte

extension IETF.RFC.`10025`.Cookie {

    @frozen public struct Pair {

        public let name: String

        public let value: String

        public init(name: IETF.RFC.`10025`.Cookie.Name, value: String) throws(Error) {
            guard Self.isCookieValue(value.octets[...]) else { throw .invalidValue(value) }
            self.name = name.rawValue
            self.value = value
        }

        public init(name: String, value: String) throws(Error) {
            let checked: IETF.RFC.`10025`.Cookie.Name
            do throws(IETF.RFC.`10025`.Cookie.Name.Error) {
                checked = try IETF.RFC.`10025`.Cookie.Name(name)
            } catch {
                throw .invalidName(name)
            }
            try self.init(name: checked, value: value)
        }
    }
}

extension IETF.RFC.`10025`.Cookie.Pair: Equatable, Hashable, CustomStringConvertible {

    public var serialized: String { "\(name)=\(value)" }

    public var description: String { serialized }

    public init(_ segment: some StringProtocol) throws(Error) {
        try self.init(octets: segment.octets[...])
    }

    init(octets: ArraySlice<Byte>) throws(Error) {
        guard let separator = octets.firstIndex(where: { $0.code == .equalsSign }) else {
            throw .missingNameValueSeparator(octets.text)
        }
        var name = octets[..<separator]
        while name.last?.isWhitespace == true { name = name.dropLast() }
        var value = octets[(separator + 1)...]
        while value.first?.isWhitespace == true { value = value.dropFirst() }
        try self.init(name: name.text, value: value.text)
    }

    private static func isCookieValue(_ value: ArraySlice<Byte>) -> Bool {
        var octets = value
        if octets.count >= 2, octets.first?.code == .dquote, octets.last?.code == .dquote {
            octets = octets.dropFirst().dropLast()
        }
        return octets.allSatisfy { octet in
            let number = octet.bitPattern
            return number == 0x21
                || (0x23...0x2B).contains(number)
                || (0x2D...0x3A).contains(number)
                || (0x3C...0x5B).contains(number)
                || (0x5D...0x7E).contains(number)
        }
    }
}
