import IETF_RFC_10025
import IETF_RFC_3986
import Testing

@Suite
struct `IETF.RFC.10025.Cookie.Host Tests` {

    private typealias Host = IETF.RFC.`10025`.Cookie.Host
    private typealias Path = IETF.RFC.`10025`.Cookie.Path

    @Test(.tags(.`section 2.4`, .`section 5.1.2`))
    func `canonicalizes a host name to lower case A-labels`() {
        #expect(Host("WWW.Bücher.Example")?.rawValue == "www.xn--bcher-kva.example")
        #expect(Host("xn--bcher-kva.example")?.rawValue == "xn--bcher-kva.example")
        for name in ["", "a..b", "-a.example", "ab--cd.example", "xn--abc-.example", "a_b.example"] {
            #expect(Host(name) == nil, "\(name)")
        }
    }

    @Test(.tags(.`section 5.1.2`))
    func `canonicalizes the host of a request URI`() throws {
        #expect(Host(try IETF.RFC.`3986`.URI.Host("WWW.Site.Example"))?.rawValue == "www.site.example")
        #expect(Host(try IETF.RFC.`3986`.URI.Host("b%C3%BCcher.example"))?.rawValue == "xn--bcher-kva.example")
        #expect(Host(try IETF.RFC.`3986`.URI.Host("192.0.2.1"))?.isAddress == true)
        #expect(Host(try IETF.RFC.`3986`.URI.Host("[2001:DB8::1]"))?.rawValue == "[2001:db8::1]")
        #expect(Host(.registeredName("a_b")) == nil)
    }

    @Test(.tags(.`section 5.1.3`))
    func `a host domain-matches itself and its parent domains`() throws {
        let host = try #require(Host("www.site.example"))
        #expect(host.matches(domain: "www.site.example"))
        #expect(host.matches(domain: "site.example"))
        #expect(!host.matches(domain: "ite.example"))
        #expect(!host.matches(domain: "a.www.site.example"))
        let address = try #require(Host("192.0.2.1"))
        #expect(address.isAddress)
        #expect(address.matches(domain: "192.0.2.1"))
        #expect(!address.matches(domain: "2.1"))
    }

    @Test(
        .tags(.`section 5.1.4`),
        arguments: [("", "/"), ("x", "/"), ("/", "/"), ("/a", "/"), ("/a/", "/a"), ("/a/b", "/a")]
    )
    func `the default path is the request's directory`(_ request: String, _ expected: String) {
        #expect(Path(defaultFor: request).rawValue == expected)
    }

    @Test(.tags(.`section 5.1.4`))
    func `a request path matches a cookie path at a segment boundary`() {
        #expect(Path("/a").matches(requestPath: "/a"))
        #expect(Path("/a").matches(requestPath: "/a/b"))
        #expect(Path("/a/").matches(requestPath: "/a/b"))
        #expect(!Path("/a").matches(requestPath: "/ab"))
        #expect(!Path("/a/b").matches(requestPath: "/a"))
    }
}
