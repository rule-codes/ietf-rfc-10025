extension IETF.RFC.`10025`.Cookie.Store {

    @frozen public struct Source: Hashable {

        public var host: String

        public var path: String

        public var isSecure: Bool

        public var api: API

        public var isSameSite: Bool

        public var isTopLevelNavigation: Bool

        public init(
            host: String,
            path: String = "/",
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
