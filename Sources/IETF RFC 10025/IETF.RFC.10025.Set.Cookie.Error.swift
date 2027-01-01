extension IETF.RFC.`10025`.Set.Cookie {

    @frozen public enum Error: Swift::Error, Equatable {

        case invalidMaxAge(Swift.Duration)

        case invalidExpires(Int64)

        case invalidPath(String)

        case invalidExtension(String)

        case unmetPrefix(IETF.RFC.`10025`.Cookie.Prefix)

        case insecureSameSiteNone
    }
}

extension IETF.RFC.`10025`.Set.Cookie.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .invalidMaxAge(let value):
            return "Set-Cookie Max-Age \(value) is not a positive number of whole seconds that fits in 64 bits (RFC 10025 section 4.1.1)"

        case .invalidExpires(let seconds):
            return "Set-Cookie Expires at \(seconds) seconds has no date with a four-digit year (RFC 10025 section 4.1.1)"

        case .invalidPath(let value):
            return "Set-Cookie Path value '\(value)' holds a ';' or a control character (RFC 10025 section 4.1.1)"

        case .invalidExtension(let value):
            return "Set-Cookie extension '\(value)' is not an extension-av of its own (RFC 10025 section 4.1.1)"

        case .unmetPrefix(let prefix):
            return "A user agent rejects a '\(prefix.rawValue)' cookie without what the prefix requires (RFC 10025 section 5.7)"

        case .insecureSameSiteNone:
            return "A user agent rejects SameSite=None without Secure (RFC 10025 section 5.7)"
        }
    }
}

extension IETF.RFC.`10025`.Set.Cookie.Error: Swift.Hashable {}
