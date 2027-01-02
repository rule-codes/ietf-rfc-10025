extension IETF.RFC.`10025`.Cookie {

    @frozen public enum Prefix: String, Hashable, CaseIterable {

        case secure = "__Secure-"

        case host = "__Host-"
    }
}

extension IETF.RFC.`10025`.Cookie.Prefix {

    public init?(of name: some StringProtocol) {
        let octets = name.octets[...]
        for prefix in Self.allCases where octets.hasPrefix(ignoringCase: prefix.rawValue) {
            self = prefix
            return
        }
        return nil
    }

    public func allows(
        secureOnly: IETF.RFC.`10025`.Cookie.Restriction,
        hostOnly: IETF.RFC.`10025`.Cookie.Restriction,
        path: IETF.RFC.`10025`.Cookie.Path?
    ) -> Bool {
        switch self {
        case .secure: secureOnly == .restricted

        case .host:
            secureOnly == .restricted && hostOnly == .restricted && path == IETF.RFC.`10025`.Cookie.Path("/")
        }
    }
}
