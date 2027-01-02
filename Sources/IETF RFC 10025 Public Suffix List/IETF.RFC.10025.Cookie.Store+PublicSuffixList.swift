#if PublicSuffixList
    import IETF_RFC_1123
    public import IETF_RFC_10025
    import Public_Suffix_List
    public import Time

    extension IETF.RFC.`10025`.Cookie.Store {

        public mutating func receive(
            _ cookie: IETF.RFC.`10025`.Set.Cookie.Received,
            from source: Source,
            at now: Time.Instant
        ) throws(Refusal) {
            try receive(cookie, from: source, at: now, isPublicSuffix: Self.isListed)
        }

        public mutating func cookieString(for retrieval: Retrieval, at now: Time.Instant) -> String? {
            cookieString(for: retrieval, at: now, isPublicSuffix: Self.isListed)
        }

        private static func isListed(_ name: String) -> Bool {
            do throws(IETF.RFC.`1123`.Domain.Error) {
                return PublicSuffixList.contains(try IETF.RFC.`1123`.Domain(name))
            } catch {
                return false
            }
        }
    }
#endif
