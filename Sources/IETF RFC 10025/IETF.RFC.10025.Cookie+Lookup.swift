extension IETF.RFC.`10025`.Cookie {

    public func value(named name: some StringProtocol) -> String? {
        pairs.first { $0.name == name }?.value
    }

    public func value(named name: Name) -> String? {
        value(named: name.description)
    }

    public static func value(named name: some StringProtocol, in header: some StringProtocol) -> String? {
        parse(skippingInvalidPairs: header).value(named: name)
    }
}
