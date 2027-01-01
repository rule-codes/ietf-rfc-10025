extension IETF.RFC.`10025`.Cookie {

    @frozen public struct Domain: Hashable {

        public let rawValue: String

        public init?(_ text: some StringProtocol) {
            guard !text.isEmpty else { return nil }
            self.rawValue = text.lowercased()
        }
    }
}

extension IETF.RFC.`10025`.Cookie.Domain: CustomStringConvertible {

    public var description: String { rawValue }
}
