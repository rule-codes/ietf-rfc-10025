import ASCII
import Byte
public import IETF_RFC_1123
public import IETF_RFC_3986
import IETF_RFC_5322
import IETF_RFC_9110
public import Time

extension IETF.RFC.`10025`.Set {

    @frozen public struct Cookie {

        public let pair: IETF.RFC.`10025`.Cookie.Pair

        public let expires: Time.Instant?

        public let maxAge: Swift.Duration?

        public let domain: IETF.RFC.`1123`.Domain?

        public let path: IETF.RFC.`3986`.URI.Path?

        public let secure: Bool

        public let httpOnly: Bool

        public let sameSite: SameSite?

        public let extensions: [String]

        public init(
            pair: IETF.RFC.`10025`.Cookie.Pair,
            expires: Time.Instant? = nil,
            maxAge: Swift.Duration? = nil,
            domain: IETF.RFC.`1123`.Domain? = nil,
            path: IETF.RFC.`3986`.URI.Path? = nil,
            secure: Bool = false,
            httpOnly: Bool = false,
            sameSite: SameSite? = nil,
            extensions: [String] = []
        ) throws(Error) {
            if let maxAge,
                maxAge < .seconds(1) || maxAge > .seconds(Int64.max) || maxAge.components.attoseconds != 0
            {
                throw .invalidMaxAge(maxAge)
            }
            if let expires, !Self.years.contains(expires.seconds) { throw .invalidExpires(expires.seconds) }
            if let path, !Self.isAttributeOctets(path.description.octets[...]) { throw .invalidPath(path.description) }
            if let invalid = extensions.first(where: { !Self.isExtension($0.octets[...]) }) {
                throw .invalidExtension(invalid)
            }
            if sameSite == SameSite.none, !secure { throw .insecureSameSiteNone }
            if let prefix = IETF.RFC.`10025`.Cookie.Prefix(of: pair.name),
                !prefix.allows(
                    secureOnly: secure ? .restricted : .unrestricted,
                    hostOnly: domain == nil ? .restricted : .unrestricted,
                    path: path.map { IETF.RFC.`10025`.Cookie.Path($0.description) }
                )
            {
                throw .unmetPrefix(prefix)
            }
            self.pair = pair
            self.expires = expires
            self.maxAge = maxAge
            self.domain = domain
            self.path = path
            self.secure = secure
            self.httpOnly = httpOnly
            self.sameSite = sameSite
            self.extensions = extensions
        }
    }
}

extension IETF.RFC.`10025`.Set.Cookie: Equatable, Hashable, CustomStringConvertible {

    public var headerValue: String {
        var result = pair.serialized
        if let expires {
            let date = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: expires.seconds)
            result += "; Expires=" + IETF.RFC.`9110`.Field.Value(dateTime: date).text
        }
        if let maxAge { result += "; Max-Age=" + String(maxAge.components.seconds) }
        if let domain { result += "; Domain=" + domain.description }
        if let path { result += "; Path=" + path.description }
        if secure { result += "; Secure" }
        if httpOnly { result += "; HttpOnly" }
        if let sameSite { result += "; SameSite=" + sameSite.rawValue }
        for item in extensions { result += "; " + item }
        return result
    }

    public var description: String { headerValue }

    private static var years: ClosedRange<Int64> { -62_167_219_200...253_402_300_799 }

    private static func isAttributeOctets(_ value: ArraySlice<Byte>) -> Bool {
        value.allSatisfy { (0x20...0x7E).contains($0.bitPattern) && $0.code != .semicolon }
    }

    private static func isExtension(_ value: ArraySlice<Byte>) -> Bool {
        guard !value.isEmpty, isAttributeOctets(value), value.trimmed.count == value.count else { return false }
        let name = value.prefix { $0.code != .equalsSign }.trimmed
        let known = ["expires", "max-age", "domain", "path", "secure", "httponly", "samesite"]
        return !known.contains { name.equals(ignoringCase: $0) }
    }
}
