import ASCII
import Byte
public import Time

extension IETF.RFC.`10025`.Set.Cookie {

    @frozen public struct Received: Hashable {

        public var name: String

        public var value: String

        public var expires: Time.Instant?

        public var maxAge: Int?

        public var domain: IETF.RFC.`10025`.Cookie.Domain?

        public var path: IETF.RFC.`10025`.Cookie.Path?

        public var secure: Bool

        public var httpOnly: Bool

        public var sameSite: SameSite?

        public init(
            name: String,
            value: String,
            expires: Time.Instant? = nil,
            maxAge: Int? = nil,
            domain: IETF.RFC.`10025`.Cookie.Domain? = nil,
            path: IETF.RFC.`10025`.Cookie.Path? = nil,
            secure: Bool = false,
            httpOnly: Bool = false,
            sameSite: SameSite? = nil
        ) {
            self.name = name
            self.value = value
            self.expires = expires
            self.maxAge = maxAge
            self.domain = domain
            self.path = path
            self.secure = secure
            self.httpOnly = httpOnly
            self.sameSite = sameSite
        }
    }
}

extension IETF.RFC.`10025`.Set.Cookie.Received {

    public init(_ text: some StringProtocol) throws(Error) {
        let octets = text.octets
        guard !octets.contains(where: { $0.isForbiddenInCookie }) else { throw .controlCharacter }
        var segments = octets.split(omittingEmptySubsequences: false) { $0.code == .semicolon }[...]
        let pair = segments.popFirst() ?? octets[...]
        let name: ArraySlice<Byte>
        let value: ArraySlice<Byte>
        if let separator = pair.firstIndex(where: { $0.code == .equalsSign }) {
            name = pair[..<separator].trimmed
            value = pair[(separator + 1)...].trimmed
        } else {
            name = []
            value = pair.trimmed
        }
        guard name.count + value.count <= 4096 else { throw .tooLong(name.count + value.count) }
        self.init(name: name.text, value: value.text)
        for segment in segments {
            read(attribute: segment)
        }
    }

    private mutating func read(attribute: ArraySlice<Byte>) {
        let separator = attribute.firstIndex { $0.code == .equalsSign }
        let name = attribute[..<(separator ?? attribute.endIndex)].trimmed
        let value = (separator.map { attribute[($0 + 1)...] } ?? []).trimmed
        guard value.count <= 1024 else { return }
        if name.equals(ignoringCase: "expires") {
            if let date = IETF.RFC.`10025`.Cookie.Date(value.text) { expires = date.instant }
        } else if name.equals(ignoringCase: "max-age") {
            let isNegative = value.first?.code == .hyphen
            let digits = isNegative ? value.dropFirst() : value
            guard !digits.isEmpty, digits.allSatisfy({ $0.isDigit }) else { return }
            maxAge = Int(value.text) ?? (isNegative ? Int.min : Int.max)
        } else if name.equals(ignoringCase: "domain") {
            let attribute = value.first?.code == .period ? value.dropFirst() : value
            domain = IETF.RFC.`10025`.Cookie.Domain(attribute.text)
        } else if name.equals(ignoringCase: "path") {
            path = value.first?.code == .solidus ? IETF.RFC.`10025`.Cookie.Path(value.text) : nil
        } else if name.equals(ignoringCase: "secure") {
            secure = true
        } else if name.equals(ignoringCase: "httponly") {
            httpOnly = true
        } else if name.equals(ignoringCase: "samesite") {
            sameSite = IETF.RFC.`10025`.Set.Cookie.SameSite(caseInsensitive: value.text)
        }
    }
}
