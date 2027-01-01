public import IETF_RFC_3986

extension IETF.RFC.`10025`.Cookie.Store {

    @frozen public struct Retrieval: Hashable {

        public var host: IETF.RFC.`3986`.URI.Host

        public var path: IETF.RFC.`3986`.URI.Path

        public var isSecure: Bool

        public var api: API

        public var isSameSite: Bool

        public var isSafeMethod: Bool

        public var isTopLevel: Bool

        public var laxAllowingUnsafe: Swift.Duration?

        public init(
            host: IETF.RFC.`3986`.URI.Host,
            path: IETF.RFC.`3986`.URI.Path = [],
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
