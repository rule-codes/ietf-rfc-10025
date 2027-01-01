import Byte
import IETF_RFC_10025
import Testing

@Suite
struct `IETF.RFC.10025.Cookie Tests` {

    @Test(.tags(.`section 4.2.1`, .`section 4.2.2`, .`section 3.1`, .`rule cookie`, .`rule cookie-string`))
    func `reads the pairs of a cookie string in order and writes them back`() throws {
        let cookie = try IETF.RFC.`10025`.Cookie("SID=31d4d96e407aad42; lang=en-US")
        #expect(cookie.pairs.map(\.name) == ["SID", "lang"])
        #expect(cookie.headerValue == "SID=31d4d96e407aad42; lang=en-US")
        #expect(cookie.value(named: "lang") == "en-US")
        #expect(cookie.value(named: "LANG") == nil)
        #expect(IETF.RFC.`10025`.Cookie.value(named: "SID", in: "a; SID=1; SID=2") == "1")
    }

    @Test(.tags(.`section 4.2.1`))
    func `reads the cookie header fields an intermediary split`() throws {
        let cookie = try IETF.RFC.`10025`.Cookie(fields: ["a=1", "b=2"])
        #expect(cookie.headerValue == "a=1; b=2")
    }

    @Test(.tags(.`section 4.1.1`, .`rule cookie-pair`))
    func `trims the whitespace around the equals sign`() throws {
        let pair = try IETF.RFC.`10025`.Cookie.Pair("a \t= 1")
        #expect(pair.serialized == "a=1")
        #expect(try IETF.RFC.`10025`.Cookie.Pair("t=a=b").value == "a=b")
    }

    @Test(.tags(.`section 4.1.1`, .`rule cookie-name`, .`rule token`))
    func `a cookie name is a token`() {
        #expect(throws: IETF.RFC.`10025`.Cookie.Name.Error.empty) { try IETF.RFC.`10025`.Cookie.Name("") }
        #expect(throws: IETF.RFC.`10025`.Cookie.Name.Error.invalidCharacter(Byte(bitPattern: 0x20))) {
            try IETF.RFC.`10025`.Cookie.Name("a b")
        }
    }

    @Test(.tags(.`rule cookie-value`, .`rule cookie-octet`))
    func `a cookie value is cookie octets, quoted or not`() throws {
        #expect(try IETF.RFC.`10025`.Cookie.Pair(name: "a", value: "\"b\"").value == "\"b\"")
        for value in ["b c", "b,c", "b;c", "b\\c", "\"b", "é"] {
            #expect(throws: IETF.RFC.`10025`.Cookie.Pair.Error.invalidValue(value)) {
                try IETF.RFC.`10025`.Cookie.Pair(name: "a", value: value)
            }
        }
    }

    @Test(.tags(.`section 4.2.1`))
    func `an invalid segment is reported or skipped`() {
        #expect(
            throws: IETF.RFC.`10025`.Cookie.Error.invalidPair("b", .missingNameValueSeparator("b"))
        ) { try IETF.RFC.`10025`.Cookie("a=1; b") }
        #expect(throws: IETF.RFC.`10025`.Cookie.Error.emptyCookieString) { try IETF.RFC.`10025`.Cookie("") }
        #expect(IETF.RFC.`10025`.Cookie.parse(skippingInvalidPairs: "a=1; b; c=3").headerValue == "a=1; c=3")
    }
}
