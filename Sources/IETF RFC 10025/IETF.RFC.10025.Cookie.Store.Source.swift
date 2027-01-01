public import IETF_RFC_3986

extension IETF.RFC.`10025`.Cookie.Store {

    @frozen public struct Source: Hashable {

        public var host: IETF.RFC.`3986`.URI.Host

        public var path: IETF.RFC.`3986`.URI.Path

        public var isSecure: Bool

        public var api: API

        public var isSameSite: Bool

        public var isTopLevelNavigation: Bool

        public init(
            host: IETF.RFC.`3986`.URI.Host,
            path: IETF.RFC.`3986`.URI.Path = [],
            isSecure: Bool,
            api: API = .http,
            isSameSite: Bool = true,
            isTopLevelNavigation: Bool = false
        ) {
            self.host = host
            self.path = path
            self.isSecure = isSecure
            self.api = api
            self.isSameSite = isSameSite
            self.isTopLevelNavigation = isTopLevelNavigation
        }
    }
}
