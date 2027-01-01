import ASCII
import Byte

extension IETF.RFC.`10025` {

    @frozen public struct Cookie {

        public var pairs: [Pair]

        public init(pairs: [Pair]) {
            self.pairs = pairs
        }
    }
}

extension IETF.RFC.`10025`.Cookie: Equatable, Hashable, CustomStringConvertible {

    public var headerValue: String {
        var result = ""
        for pair in pairs {
            if !result.isEmpty { result += "; " }
            result += pair.serialized
        }
        return result
    }

    public var description: String { headerValue }

    public init(_ value: some StringProtocol) throws(Error) {
        guard !value.isEmpty else { throw .emptyCookieString }
        var pairs: [Pair] = []
        for segment in Self.segments(of: value.octets) {
            do throws(Pair.Error) {
                pairs.append(try Pair(octets: segment))
            } catch {
                throw .invalidPair(segment.text, error)
            }
        }
        self.pairs = pairs
    }

    public init(fields: some Swift.Collection<some StringProtocol>) throws(Error) {
        try self.init(fields.map { String($0) }.joined(separator: "; "))
    }

    public static func parse(skippingInvalidPairs value: some StringProtocol) -> Self {
        var pairs: [Pair] = []
        for segment in Self.segments(of: value.octets) {
            do throws(Pair.Error) {
                pairs.append(try Pair(octets: segment))
            } catch {
                continue
            }
        }
        return Self(pairs: pairs)
    }

    static func segments(of octets: [Byte]) -> [ArraySlice<Byte>] {
        var segments: [ArraySlice<Byte>] = []
        var start = octets.startIndex
        var index = octets.startIndex
        while index < octets.endIndex {
            if octets[index].code == .semicolon, index + 1 < octets.endIndex, octets[index + 1].code == .sp {
                segments.append(octets[start..<index])
                index += 2
                start = index
            } else {
                index += 1
            }
        }
        segments.append(octets[start...])
        return segments
    }
}
