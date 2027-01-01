extension IETF.RFC.`10025`.Cookie.Store {

    @frozen public enum Refusal: Swift::Error, Hashable {

        case empty

        case controlCharacter

        case tooLong

        case invalidDomain

        case publicSuffix

        case invalidHost

        case domainMismatch

        case insecureSource

        case httpOnly

        case overlaysSecureCookie

        case crossSite

        case insecureSameSiteNone

        case unmetPrefix(IETF.RFC.`10025`.Cookie.Prefix)
    }
}
