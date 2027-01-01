extension IETF.RFC.`10025`.Set.Cookie {

    @frozen public enum SameSite: String, Hashable, CaseIterable {

        case strict = "Strict"

        case lax = "Lax"

        case none = "None"
    }
}

extension IETF.RFC.`10025`.Set.Cookie.SameSite {

    public init?(caseInsensitive value: some StringProtocol) {
        let octets = value.octets[...]
        for sameSite in Self.allCases where octets.equals(ignoringCase: sameSite.rawValue) {
            self = sameSite
            return
        }
        return nil
    }
}
