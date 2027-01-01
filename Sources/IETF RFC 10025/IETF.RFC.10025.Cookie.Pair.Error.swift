extension IETF.RFC.`10025`.Cookie.Pair {

    @frozen public enum Error: Swift::Error, Equatable {

        case missingNameValueSeparator(String)

        case invalidName(String)

        case invalidValue(String)
    }
}

extension IETF.RFC.`10025`.Cookie.Pair.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .missingNameValueSeparator(let segment):
            return "Cookie pair '\(segment)' has no '=' separating name and value (RFC 10025 section 4.1.1)"

        case .invalidName(let name):
            return "Cookie name '\(name)' is not a token (RFC 10025 section 4.1.1 cookie-name)"

        case .invalidValue(let value):
            return "Cookie value '\(value)' holds a character outside cookie-octet (RFC 10025 section 4.1.1 cookie-value)"
        }
    }
}

extension IETF.RFC.`10025`.Cookie.Pair.Error: Swift.Hashable {}
