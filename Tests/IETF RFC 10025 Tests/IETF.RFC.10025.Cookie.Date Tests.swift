import IETF_RFC_10025
import Testing
import Time

@Suite
struct `IETF.RFC.10025.Cookie.Date Tests` {

    private static func seconds(_ text: String) -> Int64? {
        IETF.RFC.`10025`.Cookie.Date(text)?.instant.seconds
    }

    @Test(
        .tags(
            .`section 5.1`,
            .`section 5.1.1`,
            .`rule cookie-date`,
            .`rule date-token-list`,
            .`rule date-token`,
            .`rule delimiter`,
            .`rule non-delimiter`,
            .`rule non-digit`,
            .`rule day-of-month`,
            .`rule month`,
            .`rule year`,
            .`rule time`,
            .`rule hms-time`,
            .`rule time-field`
        ),
        arguments: [
            "Sun, 06 Nov 1994 08:49:37 GMT",
            "Sunday, 06-Nov-94 08:49:37 GMT",
            "Sun Nov  6 08:49:37 1994",
            "1994th NOVEMBER 6th 8:49:37x",
        ]
    )
    func `reads the dates servers send`(_ text: String) {
        #expect(Self.seconds(text) == 784_111_777)
    }

    @Test(.tags(.`section 5.1.1`))
    func `a two-digit year below 70 is in this century`() {
        #expect(Self.seconds("01 Jan 00 00:00:00") == 946_684_800)
    }

    @Test(
        .tags(.`section 5.1.1`),
        arguments: [
            "Nov 1994 08:49:37", "06 Nov 1600 08:49:37", "31 Feb 2000 00:00:00", "06 Nov 1994 24:00:00",
            "06 Nov 1994 00:60:00", "06 Nov 1994 00:00:60", "32 Nov 1994 00:00:00", "never",
        ]
    )
    func `fails on a missing or impossible part`(_ text: String) {
        #expect(Self.seconds(text) == nil)
    }
}
