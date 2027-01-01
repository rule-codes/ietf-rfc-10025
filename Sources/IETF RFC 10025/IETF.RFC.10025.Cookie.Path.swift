import ASCII
import Byte

extension IETF.RFC.`10025`.Cookie {

    @frozen public struct Path: Hashable {

        public let rawValue: String

        public init(_ rawValue: some StringProtocol) {
            self.rawValue = String(rawValue)
        }
    }
}

extension IETF.RFC.`10025`.Cookie.Path: CustomStringConvertible {

    public var description: String { rawValue }

    public init(defaultFor requestPath: some StringProtocol) {
        let octets = requestPath.octets
        guard octets.first?.code == .solidus, let last = octets.lastIndex(where: { $0.code == .solidus }),
            last != octets.startIndex
        else {
            self.init("/")
            return
        }
        self.init(octets[..<last].text)
    }

    public func matches(requestPath: some StringProtocol) -> Bool {
        let request = requestPath.octets
        let cookie = rawValue.octets
        guard request.starts(with: cookie) else { return false }
        let rest = request.dropFirst(cookie.count)
        return rest.isEmpty || cookie.last?.code == .solidus || rest.first?.code == .solidus
    }
}
