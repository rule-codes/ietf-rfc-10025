extension IETF.RFC.`10025`.Cookie.Store {

    @frozen public struct Retrieval: Hashable {

        public var host: String

        public var path: String

        public var isSecure: Bool

        public var api: API

        public var isSameSite: Bool

        public var isSafeMethod: Bool

        public var isTopLevel: Bool

        public var laxAllowingUnsafe: Swift.Duration?

        public init(
            host: String,
            path: String = "/",
            isSecure: Bool,
            api: API = .http,
            isSameSite: Bool = true,
            isSafeMethod: Bool = true,
            isTopLevel: Bool = false,
            laxAllowingUnsafe: Swift.Duration? = nil
        ) {
            self.host = host
            self.path = path
            self.isSecure = isSecure
            self.api = api
            self.isSameSite = isSameSite
            self.isSafeMethod = isSafeMethod
            self.isTopLevel = isTopLevel
            self.laxAllowingUnsafe = laxAllowingUnsafe
        }
    }
}
