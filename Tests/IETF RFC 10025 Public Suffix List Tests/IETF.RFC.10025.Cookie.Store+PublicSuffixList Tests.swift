#if PublicSuffixList
    import IETF_RFC_10025
    import IETF_RFC_10025_Public_Suffix_List
    import IETF_RFC_3986
    import Testing
    import Time

    @Suite
    struct `IETF.RFC.10025.Cookie.Store+PublicSuffixList Tests` {

        private typealias Store = IETF.RFC.`10025`.Cookie.Store

        private static let now = Time.Instant(secondsSinceUnixEpoch: 1_000_000)

        private static func receive(_ header: String, from host: String, into store: inout Store) throws {
            try store.receive(.init(header), from: .init(host: .registeredName(host), isSecure: true), at: now)
        }

        @Test(arguments: [("shop.co.uk", "co.uk"), ("user.github.io", "github.io"), ("www.example.com", "com"), ("www.example.com", ".COM")])
        func `refuses a cookie for a whole public suffix`(host: String, domain: String) throws {
            var store = Store()
            #expect(throws: Store.Refusal.publicSuffix) {
                try Self.receive("a=1; Domain=\(domain)", from: host, into: &store)
            }
            #expect(store.entries.isEmpty)
        }

        @Test
        func `keeps a cookie for a registered domain and sends it to each host below`() throws {
            var store = Store()
            try Self.receive("a=1; Domain=shop.co.uk", from: "www.shop.co.uk", into: &store)
            let sibling = Store.Retrieval(host: .registeredName("api.shop.co.uk"), isSecure: true)
            let other = Store.Retrieval(host: .registeredName("other.co.uk"), isSecure: true)
            #expect(store.cookieString(for: sibling, at: Self.now) == "a=1")
            #expect(store.cookieString(for: other, at: Self.now) == nil)
        }

        @Test
        func `keeps a cookie that a public suffix sets for itself on that host alone`() throws {
            var store = Store()
            try Self.receive("a=1; Domain=github.io", from: "github.io", into: &store)
            #expect(store.entries.map(\.hostOnly) == [true])
        }

        @Test
        func `does not send a stored cookie whose domain has become a public suffix`() throws {
            var store = Store()
            try store.receive(
                .init("a=1; Domain=co.uk"),
                from: .init(host: .registeredName("shop.co.uk"), isSecure: true),
                at: Self.now,
                isPublicSuffix: { _ in false }
            )
            let retrieval = Store.Retrieval(host: .registeredName("other.co.uk"), isSecure: true)
            #expect(store.cookieString(for: retrieval, at: Self.now) == nil)
        }
    }
#endif
