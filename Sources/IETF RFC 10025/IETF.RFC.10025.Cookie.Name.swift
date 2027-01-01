import Byte
import IETF_RFC_9110

extension IETF.RFC.`10025`.Cookie {

    @frozen public struct Name: Hashable {

        public let rawValue: String

        public init(_ rawValue: some StringProtocol) throws(Error) {
            guard !rawValue.isEmpty else { throw .empty }
            if let octet = rawValue.utf8.first(where: { !IETF.RFC.`9110`.Token.isTchar($0) }) {
                throw .invalidCharacter(Byte(bitPattern: octet))
            }
            self.rawValue = String(rawValue)
        }
    }
}

extension IETF.RFC.`10025`.Cookie.Name: CustomStringConvertible {

    public var description: String { rawValue }
}
