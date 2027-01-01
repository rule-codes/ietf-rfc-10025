public import Byte

extension IETF.RFC.`10025`.Cookie.Name {

    @frozen public enum Error: Swift::Error, Equatable {

        case empty

        case invalidCharacter(Byte)
    }
}

extension IETF.RFC.`10025`.Cookie.Name.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .empty:
            return "A cookie name is empty (RFC 10025 section 4.1.1 cookie-name)"

        case .invalidCharacter(let octet):
            return "A cookie name holds the octet \(octet.bitPattern), which is not a token octet (RFC 10025 section 4.1.1)"
        }
    }
}

extension IETF.RFC.`10025`.Cookie.Name.Error: Swift.Hashable {}
