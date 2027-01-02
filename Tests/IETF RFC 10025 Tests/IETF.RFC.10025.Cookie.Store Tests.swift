import IETF_RFC_10025
import IETF_RFC_3986
import Testing
import Time

@Suite
struct `IETF.RFC.10025.Cookie.Store Tests` {

    private typealias Store = IETF.RFC.`10025`.Cookie.Store

    private static let now = Time.Instant(secondsSinceUnixEpoch: 1_000_000)
    private static let secure = Store.Source(host: .registeredName("www.site.example"), path: ["docs", "a"], isSecure: true)
    private static let plain = Store.Source(host: .registeredName("www.site.example"), path: ["docs", "a"], isSecure: false)
    private static let request = Store.Retrieval(host: .registeredName("www.site.example"), path: ["docs", "b"], isSecure: true)

    private static func isExample(_ name: String) -> Bool { name == "example" }

    private static func store(
        _ headers: [String],
        from source: Store.Source = secure,
        at now: Time.Instant = now
    ) throws -> Store {
        var store = Store()
        for header in headers {
            try store.receive(IETF.RFC.`10025`.Set.Cookie.Received(header), from: source, at: now, isPublicSuffix: isExample)
        }
        return store
    }

    private static func refusal(
        _ header: String,
        from source: Store.Source = secure,
        into store: Store = Store(),
        isPublicSuffix: (String) -> Bool = isExample
    ) throws -> Store.Refusal? {
        var store = store
        let cookie = try IETF.RFC.`10025`.Set.Cookie.Received(header)
        do throws(Store.Refusal) {
            try store.receive(cookie, from: source, at: now, isPublicSuffix: isPublicSuffix)
            return nil
        } catch {
            return error
        }
    }

    private static func string(_ store: Store, for retrieval: Store.Retrieval = request, after seconds: Int = 0) -> String? {
        var store = store
        return store.cookieString(for: retrieval, at: now.advanced(clamping: .seconds(seconds)), isPublicSuffix: isExample)
    }

    @Test(.tags(.`section 5.7`, .`section 5.8`, .`section 5.8.1`, .`section 5.8.3`, .`section 3.1`))
    func `returns the longest path first, then the earliest cookie`() throws {
        let store = try Self.store(["a=1; Path=/", "b=2", "c=3; Path=/", "nameless"])
        #expect(store.entries.map(\.path.rawValue) == ["/", "/docs", "/", "/docs"])
        #expect(Self.string(store) == "b=2; nameless; a=1; c=3")
    }

    @Test(.tags(.`section 5.7`, .`section 4.1.2`))
    func `replaces a cookie of the same name, domain and path and keeps its creation time`() throws {
        var store = try Self.store(["a=1"])
        let later = Self.now.advanced(clamping: .seconds(10))
        try store.receive(.init("a=2"), from: Self.secure, at: later, isPublicSuffix: Self.isExample)
        #expect(store.entries.map(\.value) == ["2"])
        #expect(store.entries.map(\.created) == [Self.now])
        try store.receive(.init("a=; Max-Age=0"), from: Self.secure, at: later, isPublicSuffix: Self.isExample)
        #expect(store.entries.isEmpty)
    }

    @Test(.tags(.`section 5.7`, .`section 5.1.3`, .`section 4.1.2.3`, .`section 5.8.3`, .`section 8.9`))
    func `a host-only cookie stays on its host and a domain cookie covers subdomains`() throws {
        let store = try Self.store(["a=1; Path=/", "b=2; Path=/; Domain=site.example"])
        let sibling = Store.Retrieval(host: .registeredName("api.site.example"), isSecure: true)
        #expect(Self.string(store, for: sibling) == "b=2")
        #expect(try Self.refusal("a=1; Domain=other.example") == .domainMismatch)
        #expect(try Self.refusal("a=1; Domain=example") == .publicSuffix)
        #expect(try Self.refusal("a=1; Domain=é.example") == .invalidDomain)
        #expect(try Self.refusal("a=1", from: .init(host: .registeredName("a_b"), isSecure: true)) == .invalidHost)
        #expect(
            try Self.refusal("a=1; Domain=example", from: .init(host: .registeredName("example"), isSecure: true)) == nil
        )
    }

    @Test(.tags(.`section 5.7`, .`section 5.1.2`, .`section 5.1.3`))
    func `a cookie's domain is the canonical request host or the parent it names`() throws {
        var store = Store()
        let source = Store.Source(host: .registeredName("www.b%C3%BCcher.example"), isSecure: true)
        try store.receive(.init("a=1"), from: source, at: Self.now, isPublicSuffix: Self.isExample)
        try store.receive(.init("b=2; Domain=.XN--BCHER-KVA.Example"), from: source, at: Self.now, isPublicSuffix: Self.isExample)
        #expect(store.entries.map(\.domain.rawValue) == ["www.xn--bcher-kva.example", "xn--bcher-kva.example"])
        #expect(store.entries.map(\.hostOnly) == [true, false])
    }

    @Test(.tags(.`section 5.7`, .`section 4.1.2.5`, .`section 4.1.2.6`, .`section 5.8.2`, .`section 5.8.3`))
    func `Secure and HttpOnly limit who sets and reads a cookie`() throws {
        let store = try Self.store(["s=1; Secure", "h=2; HttpOnly"])
        var request = Self.request
        request.isSecure = false
        #expect(Self.string(store, for: request) == "h=2")
        request.isSecure = true
        request.api = .nonHTTP
        #expect(Self.string(store, for: request) == "s=1")
        var script = Self.secure
        script.api = .nonHTTP
        #expect(try Self.refusal("a=1; Secure", from: Self.plain) == .insecureSource)
        #expect(try Self.refusal("a=1; HttpOnly", from: script) == .httpOnly)
        #expect(try Self.refusal("h=3", from: script, into: store) == .httpOnly)
        #expect(try Self.refusal("s=3", from: Self.plain, into: store) == .overlaysSecureCookie)
    }

    @Test(.tags(.`section 5.7`, .`section 5.4`))
    func `ignores an empty, forbidden or wrongly prefixed cookie`() throws {
        #expect(try Self.refusal("=") == .empty)
        #expect(try Self.refusal("__secure-a=1") == .unmetPrefix(.secure))
        #expect(try Self.refusal("__HOST-a=1; Secure") == .unmetPrefix(.host))
        #expect(try Self.refusal("__Host-a=1; Secure; Path=/; Domain=site.example") == .unmetPrefix(.host))
        #expect(try Self.refusal("__Host-a=1; Secure; Path=/") == nil)
        #expect(try Self.refusal("=__Secure-a") == .unmetPrefix(.secure))
        #expect(try Self.refusal("a=1; SameSite=None") == .insecureSameSiteNone)
        var store = Store()
        #expect(throws: Store.Refusal.controlCharacter) {
            try store.receive(.init(name: "a", value: "\n"), from: Self.secure, at: Self.now, isPublicSuffix: Self.isExample)
        }
        #expect(throws: Store.Refusal.tooLong) {
            try store.receive(
                .init(name: "a", value: String(repeating: "b", count: 4096)),
                from: Self.secure,
                at: Self.now,
                isPublicSuffix: Self.isExample
            )
        }
    }

    @Test(.tags(.`section 5.5`, .`section 5.7`, .`section 7.2`, .`section 4.1.2.1`, .`section 4.1.2.2`))
    func `limits a lifetime and lets Max-Age take precedence over Expires`() throws {
        let limit = Self.now.advanced(clamping: .seconds(34_560_000))
        let store = try Self.store([
            "a=1; Max-Age=999999999", "b=2; Expires=1 Jan 9999 00:00:00", "c=3; Max-Age=5; Expires=1 Jan 9999 00:00:00",
        ])
        #expect(store.entries.map(\.expiry) == [limit, limit, Self.now.advanced(clamping: .seconds(5))])
        #expect(Self.string(store, after: 6) == "a=1; b=2")
        var short = Store(lifetimeLimit: .seconds(2))
        try short.receive(.init("a=1; Max-Age=60"), from: Self.secure, at: Self.now, isPublicSuffix: Self.isExample)
        #expect(Self.string(short, after: 3) == nil)
    }

    @Test(.tags(.`section 5.7`, .`section 4.1.2.1`))
    func `ending the session removes the cookies without an expiry`() throws {
        var store = try Self.store(["a=1", "b=2; Max-Age=60"])
        store.endSession()
        #expect(store.entries.map(\.name) == ["b"])
    }

    @Test(.tags(.`section 5.6.7.1`, .`section 5.8.3`, .`section 4.1.2.7`))
    func `enforces Strict and Lax on a cross-site retrieval`() throws {
        let store = try Self.store(["s=1; SameSite=Strict", "l=2; SameSite=Lax", "d=3", "n=4; SameSite=None; Secure"])
        var request = Self.request
        request.isSameSite = false
        #expect(Self.string(store, for: request) == "n=4")
        request.isTopLevel = true
        #expect(Self.string(store, for: request) == "l=2; d=3; n=4")
        request.isSafeMethod = false
        #expect(Self.string(store, for: request) == "n=4")
    }

    @Test(.tags(.`section 5.6.7.2`, .`section 5.8.3`))
    func `Lax-allowing-unsafe sends a recent cookie of default enforcement`() throws {
        let store = try Self.store(["l=2; SameSite=Lax", "d=3"])
        var request = Self.request
        request.isSameSite = false
        request.isTopLevel = true
        request.isSafeMethod = false
        request.laxAllowingUnsafe = .seconds(120)
        #expect(Self.string(store, for: request, after: 120) == "d=3")
        #expect(Self.string(store, for: request, after: 121) == nil)
    }

    @Test(.tags(.`section 5.7`))
    func `a cross-site response sets a SameSite cookie only on a top-level navigation`() throws {
        var source = Self.secure
        source.isSameSite = false
        #expect(try Self.refusal("a=1", from: source) == .crossSite)
        #expect(try Self.refusal("a=1; SameSite=None; Secure", from: source) == nil)
        source.isTopLevelNavigation = true
        #expect(try Self.refusal("a=1; SameSite=Strict", from: source) == nil)
    }

    @Test(.tags(.`section 6.1`, .`section 5.7`))
    func `removes excess cookies, the insecure and least recently used first`() throws {
        var store = try Self.store(["s=1; Secure", "a=2", "b=3"])
        store.removeExcess(at: Self.now, perDomain: 2)
        #expect(store.entries.map(\.name) == ["s", "b"])
        store.removeExcess(at: Self.now, total: 1)
        #expect(store.entries.map(\.name) == ["b"])
    }
}
