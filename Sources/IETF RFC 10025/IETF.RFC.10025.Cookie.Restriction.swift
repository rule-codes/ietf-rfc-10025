extension IETF.RFC.`10025`.Cookie {

    @frozen public enum Restriction: Hashable, CaseIterable {

        case restricted

        case unrestricted
    }
}
