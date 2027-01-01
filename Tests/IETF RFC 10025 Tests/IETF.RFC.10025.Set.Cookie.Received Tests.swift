import IETF_RFC_10025
import Testing
import Time

@Suite
struct `IETF.RFC.10025.Set.Cookie.Received Tests` {

    private typealias Received = IETF.RFC.`10025`.Set.Cookie.Received

    @Test(
        .tags(
            .`section 5`,
            .`section 5.6`,
            .`section 5.6.1`,
            .`section 5.6.2`,
            .`section 5.6.3`,
            .`section 5.6.4`,
            .`section 5.6.5`,
            .`section 5.6.6`,
            .`section 5.6.7`
        )
    )
    func `reads every attribute, ignoring case and outer whitespace`() throws {
        let cookie = try Received(
            " SID = 31d4 ;expires=Sun, 06 Nov 1994 08:49:37 GMT; MAX-AGE=60; Domain=.Site.Example;"
                + " path=/docs; SECURE; httponly=yes; samesite=LAX; Unknown=1"
        )
        #expect(
            cookie
                == Received(
                    name: "SID",
                    value: "31d4",
                    expires: Time.Instant(secondsSinceUnixEpoch: 784_111_777),
                    maxAge: 60,
                    domain: .init("site.example"),
                    path: .init("/docs"),
                    secure: true,
                    httpOnly: true,
                    sameSite: .lax
                )
        )
    }

    @Test(.tags(.`section 5.6`))
    func `a pair without an equals sign is a value without a name`() throws {
        #expect(try Received("token") == Received(name: "", value: "token"))
        #expect(try Received("a=") == Received(name: "a", value: ""))
    }

    @Test(.tags(.`section 5.6`))
    func `a control character or an oversize pair is ignored whole`() {
        #expect(throws: Received.Error.controlCharacter) { try Received("a=b\u{1}") }
        #expect(throws: Received.Error.tooLong(4097)) { try Received("a=" + String(repeating: "b", count: 4096)) }
        #expect(throws: Never.self) { try Received("a=\tb") }
    }

    @Test(.tags(.`section 5.6`, .`section 5.6.2`, .`section 5.6.4`, .`section 5.6.7`))
    func `an unusable attribute value is ignored or reset as the algorithm says`() throws {
        #expect(try Received("a=b; Max-Age=5; Max-Age=1x; Max-Age=; Max-Age=-").maxAge == 5)
        #expect(try Received("a=b; Max-Age=-3").maxAge == -3)
        #expect(try Received("a=b; Max-Age=99999999999999999999").maxAge == Int.max)
        #expect(try Received("a=b; Path=/x; Path=y").path == nil)
        #expect(try Received("a=b; Domain=x.example; Domain=").domain == nil)
        #expect(try Received("a=b; SameSite=Strict; SameSite=other").sameSite == nil)
        #expect(try Received("a=b; Expires=never").expires == nil)
        #expect(try Received("a=b; Path=/" + String(repeating: "c", count: 1024)).path == nil)
    }
}
