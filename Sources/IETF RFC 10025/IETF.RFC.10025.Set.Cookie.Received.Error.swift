extension IETF.RFC.`10025`.Set.Cookie.Received {

    @frozen public enum Error: Swift::Error, Equatable {

        case controlCharacter

        case tooLong(Int)
    }
}

extension IETF.RFC.`10025`.Set.Cookie.Received.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .controlCharacter:
            return "A set-cookie-string holds a control character (RFC 10025 section 5.6)"

        case .tooLong(let count):
            return "A cookie's name and value are \(count) octets, more than 4096 (RFC 10025 section 5.6)"
        }
    }
}

extension IETF.RFC.`10025`.Set.Cookie.Received.Error: Swift.Hashable {}
