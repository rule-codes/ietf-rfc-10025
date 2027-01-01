public import Time

extension IETF.RFC.`10025`.Cookie.Store {

    @frozen public struct Entry: Hashable {

        public var name: String

        public var value: String

        public var expiry: Time.Instant

        public var domain: IETF.RFC.`10025`.Cookie.Host

        public var path: IETF.RFC.`10025`.Cookie.Path

        public var created: Time.Instant

        public var lastAccessed: Time.Instant

        public var isPersistent: Bool

        public var hostOnly: Bool

        public var secureOnly: Bool

        public var httpOnly: Bool

        public var sameSite: IETF.RFC.`10025`.Set.Cookie.SameSite?

        public init(
            name: String,
            value: String,
            expiry: Time.Instant,
            domain: IETF.RFC.`10025`.Cookie.Host,
            path: IETF.RFC.`10025`.Cookie.Path,
            created: Time.Instant,
            lastAccessed: Time.Instant,
            isPersistent: Bool,
            hostOnly: Bool,
            secureOnly: Bool,
            httpOnly: Bool,
            sameSite: IETF.RFC.`10025`.Set.Cookie.SameSite?
        ) {
            self.name = name
            self.value = value
            self.expiry = expiry
            self.domain = domain
            self.path = path
            self.created = created
            self.lastAccessed = lastAccessed
            self.isPersistent = isPersistent
            self.hostOnly = hostOnly
            self.secureOnly = secureOnly
            self.httpOnly = httpOnly
            self.sameSite = sameSite
        }
    }
}
