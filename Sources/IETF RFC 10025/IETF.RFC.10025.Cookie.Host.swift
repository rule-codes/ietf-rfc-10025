import ASCII
import Byte
public import IETF_RFC_3986
import IETF_RFC_4291
import IETF_RFC_5890
import IETF_RFC_791

extension IETF.RFC.`10025`.Cookie {

    @frozen public struct Host: Hashable {

        public let rawValue: String

        public let isAddress: Bool

        public init?(_ text: some StringProtocol) {
            guard !text.isEmpty else { return nil }
            let lowercased = text.lowercased()
            let labels = lowercased.octets.split(omittingEmptySubsequences: false) { $0.code == .period }
            let isNumericEnd = labels.last.map { !$0.isEmpty && $0.allSatisfy({ $0.isDigit }) } ?? false
            if lowercased.octets.contains(where: { $0.code == .colon }) || isNumericEnd {
                self.rawValue = lowercased
                self.isAddress = true
                return
            }
            do throws(IETF.RFC.`5890`.IDNA.Error) {
                self.rawValue = try IETF.RFC.`5890`.IDNA.toASCII(lowercased)
                self.isAddress = false
            } catch {
                return nil
            }
            let reserved = rawValue.octets.split { $0.code == .period }.contains { label in
                label.dropFirst(2).starts(with: "--".octets) && !label.hasPrefix(ignoringCase: "xn--")
            }
            if reserved { return nil }
        }

        private init(canonical rawValue: String) {
            self.rawValue = rawValue
            self.isAddress = false
        }
    }
}

extension IETF.RFC.`10025`.Cookie.Host {

    public init?(_ host: IETF.RFC.`3986`.URI.Host) {
        switch host {
        case .ipv4(let address):
            self.init(address.description)

        case .ipv6(let address):
            self.init("[" + address.description + "]")

        case .ipvFuture(let literal):
            self.init("[" + literal.description + "]")

        case .registeredName(let name):
            guard let text = IETF.RFC.`3986`.percentDecodedText(name) else { return nil }
            self.init(text)
        }
    }

    func domain(matching attribute: IETF.RFC.`10025`.Cookie.Domain) -> Self? {
        guard matches(domain: attribute.description) else { return nil }
        return attribute.description == rawValue ? self : Self(canonical: attribute.description)
    }
}

extension IETF.RFC.`10025`.Cookie.Host: CustomStringConvertible {

    public var description: String { rawValue }

    public func matches(domain: some StringProtocol) -> Bool {
        if rawValue == domain { return true }
        let suffix = domain.octets
        let host = rawValue.octets
        guard !isAddress, !suffix.isEmpty, host.count > suffix.count else { return false }
        let tail = host.suffix(suffix.count + 1)
        return tail.first?.code == .period && tail.dropFirst().elementsEqual(suffix)
    }
}
