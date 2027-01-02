import IETF_RFC_10025
import IETF_RFC_1123
import IETF_RFC_3986
import IETF_RFC_9110
import Testing
import Time

@Suite
struct `IETF.RFC.10025.Set.Cookie Tests` {

    private static func pair(_ name: String = "SID", _ value: String = "31d4") throws -> IETF.RFC.`10025`.Cookie.Pair {
        try IETF.RFC.`10025`.Cookie.Pair(name: name, value: value)
    }

    @Test(
        .tags(
            .`section 4`,
            .`section 4.1`,
            .`section 4.1.1`,
            .`section 4.1.2`,
            .`section 4.1.2.1`,
            .`section 4.1.2.2`,
            .`section 4.1.2.3`,
            .`section 4.1.2.4`,
            .`section 4.1.2.5`,
            .`section 4.1.2.6`,
            .`section 4.1.2.7`,
            .`rule set-cookie`,
            .`rule set-cookie-string`,
            .`rule cookie-av`,
            .`rule expires-av`,
            .`rule sane-cookie-date`,
            .`rule max-age-av`,
            .`rule non-zero-digit`,
            .`rule domain-av`,
            .`rule domain-value`,
            .`rule path-av`,
            .`rule path-value`,
            .`rule secure-av`,
            .`rule httponly-av`,
            .`rule samesite-av`,
            .`rule samesite-value`,
            .`rule extension-av`,
            .`rule av-octet`
        )
    )
    func `writes every attribute of the server profile`() throws {
        let cookie = try IETF.RFC.`10025`.Set.Cookie(
            pair: Self.pair(),
            expires: Time.Instant(secondsSinceUnixEpoch: 784_111_777),
            maxAge: .seconds(3600),
            domain: IETF.RFC.`1123`.Domain("site.example"),
            path: IETF.RFC.`3986`.URI.Path("/docs"),
            secure: true,
            httpOnly: true,
            sameSite: .strict,
            extensions: ["Partitioned"]
        )
        #expect(
            cookie.headerValue
                == "SID=31d4; Expires=Sun, 06 Nov 1994 08:49:37 GMT; Max-Age=3600; Domain=site.example; Path=/docs; "
                + "Secure; HttpOnly; SameSite=Strict; Partitioned"
        )
    }

    @Test(.tags(.`section 4.1.1`, .`rule max-age-av`, .`rule non-zero-digit`))
    func `a max age is a positive number of whole seconds`() {
        for maxAge in [Duration.zero, .seconds(-1), .milliseconds(1500)] {
            #expect(throws: IETF.RFC.`10025`.Set.Cookie.Error.invalidMaxAge(maxAge)) {
                try IETF.RFC.`10025`.Set.Cookie(pair: Self.pair(), maxAge: maxAge)
            }
        }
    }

    @Test(
        .tags(.`section 4.1.1`, .`rule max-age-av`),
        arguments: [
            Duration.seconds(Int64.max) + .seconds(1),
            .seconds(Int64.max) + .milliseconds(1),
            .seconds(Int64.min) - .seconds(1),
        ]
    )
    func `a max age beyond what seconds can count is refused`(maxAge: Duration) {
        #expect(throws: IETF.RFC.`10025`.Set.Cookie.Error.invalidMaxAge(maxAge)) {
            try IETF.RFC.`10025`.Set.Cookie(pair: Self.pair(), maxAge: maxAge)
        }
    }

    @Test(.tags(.`section 4.1.1`, .`rule max-age-av`))
    func `the longest max age is written in full`() throws {
        let cookie = try IETF.RFC.`10025`.Set.Cookie(pair: Self.pair(), maxAge: .seconds(Int64.max))
        #expect(cookie.headerValue == "SID=31d4; Max-Age=9223372036854775807")
    }

    @Test(.tags(.`section 4.1.1`, .`rule expires-av`, .`rule sane-cookie-date`))
    func `an expiry date has a year of four digits`() {
        let late: Int64 = 253_402_300_800
        #expect(throws: IETF.RFC.`10025`.Set.Cookie.Error.invalidExpires(late)) {
            try IETF.RFC.`10025`.Set.Cookie(pair: Self.pair(), expires: Time.Instant(secondsSinceUnixEpoch: late))
        }
    }

    @Test(.tags(.`section 4.1.1`, .`section 9.3.2`, .`rule extension-av`, .`rule av-octet`))
    func `an extension is not a second known attribute and holds no separator or outer space`() {
        for item in ["", "a;b", " a", "a ", "a\r", "path=/x", "SameSite = Lax", "SECURE"] {
            #expect(throws: IETF.RFC.`10025`.Set.Cookie.Error.invalidExtension(item)) {
                try IETF.RFC.`10025`.Set.Cookie(pair: Self.pair(), extensions: [item])
            }
        }
    }

    @Test(.tags(.`section 4.1.3`, .`section 4.1.3.1`, .`section 4.1.3.2`, .`section 5.4`))
    func `a prefixed cookie has what its prefix requires`() throws {
        #expect(throws: IETF.RFC.`10025`.Set.Cookie.Error.unmetPrefix(.secure)) {
            try IETF.RFC.`10025`.Set.Cookie(pair: Self.pair("__SECURE-SID"))
        }
        #expect(throws: IETF.RFC.`10025`.Set.Cookie.Error.unmetPrefix(.host)) {
            try IETF.RFC.`10025`.Set.Cookie(pair: Self.pair("__Host-SID"), secure: true)
        }
        let cookie = try IETF.RFC.`10025`.Set.Cookie(
            pair: Self.pair("__Host-SID"),
            path: IETF.RFC.`3986`.URI.Path("/"),
            secure: true
        )
        #expect(cookie.headerValue == "__Host-SID=31d4; Path=/; Secure")
    }

    @Test(.tags(.`section 4.1.2.7`))
    func `SameSite None requires Secure`() {
        #expect(throws: IETF.RFC.`10025`.Set.Cookie.Error.insecureSameSiteNone) {
            try IETF.RFC.`10025`.Set.Cookie(pair: Self.pair(), sameSite: IETF.RFC.`10025`.Set.Cookie.SameSite.none)
        }
    }
}
