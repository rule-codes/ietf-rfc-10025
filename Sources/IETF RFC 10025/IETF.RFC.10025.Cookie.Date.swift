import ASCII
import Byte
import IETF_RFC_5322
public import Time

extension IETF.RFC.`10025`.Cookie {

    @frozen public struct Date: Hashable {

        public let instant: Time.Instant

        public init?(_ text: some StringProtocol) {
            var time: (hour: Int, minute: Int, second: Int)?
            var day: Int?
            var month: Int?
            var year: Int?
            for token in text.octets.split(whereSeparator: Self.isDelimiter) {
                if time == nil, let found = Self.time(token) {
                    time = found
                } else if day == nil, let found = Self.number(token, digits: 1...2) {
                    day = found
                } else if month == nil, let found = Self.month(token) {
                    month = found
                } else if year == nil, let found = Self.number(token, digits: 2...4) {
                    year = found
                }
            }
            guard let time, let day, let month, var year else { return nil }
            if (70...99).contains(year) { year += 1900 }
            if (0...69).contains(year) { year += 2000 }
            guard (1...31).contains(day), year >= 1601, time.hour <= 23, time.minute <= 59, time.second <= 59 else {
                return nil
            }
            do throws(IETF.RFC.`5322`.DateTime.Error) {
                let date = try IETF.RFC.`5322`.DateTime(
                    year: year,
                    month: month,
                    day: day,
                    hour: time.hour,
                    minute: time.minute,
                    second: time.second,
                    timezoneOffsetSeconds: 0
                )
                self.instant = Time.Instant(secondsSinceUnixEpoch: date.secondsSinceEpoch)
            } catch {
                return nil
            }
        }
    }
}

extension IETF.RFC.`10025`.Cookie.Date {

    private static func isDelimiter(_ octet: Byte) -> Bool {
        let number = octet.bitPattern
        return number == 0x09 || (0x20...0x2F).contains(number) || (0x3B...0x40).contains(number)
            || (0x5B...0x60).contains(number) || (0x7B...0x7E).contains(number)
    }

    private static func number(_ token: ArraySlice<Byte>, digits: ClosedRange<Int>) -> Int? {
        let leading = token.prefix(while: \.isDigit)
        return digits.contains(leading.count) ? Int(leading.text) : nil
    }

    private static func time(_ token: ArraySlice<Byte>) -> (hour: Int, minute: Int, second: Int)? {
        var rest = token
        var fields: [Int] = []
        while fields.count < 3 {
            let leading = rest.prefix(while: \.isDigit)
            guard (1...2).contains(leading.count), let value = Int(leading.text) else { return nil }
            fields.append(value)
            rest = rest.dropFirst(leading.count)
            if fields.count < 3 {
                guard rest.first?.code == .colon else { return nil }
                rest = rest.dropFirst()
            }
        }
        return (fields[0], fields[1], fields[2])
    }

    private static func month(_ token: ArraySlice<Byte>) -> Int? {
        for (number, name) in zip(1..., IETF.RFC.`5322`.DateTime.monthNames) where token.hasPrefix(ignoringCase: name) {
            return number
        }
        return nil
    }
}
