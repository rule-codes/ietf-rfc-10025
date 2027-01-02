import ASCII
import IETF_RFC_3986
public import Time

extension IETF.RFC.`10025`.Cookie {

    @frozen public struct Store: Hashable {

        public private(set) var entries: [Entry]

        public var lifetimeLimit: Swift.Duration

        public init(entries: [Entry] = [], lifetimeLimit: Swift.Duration = .seconds(34_560_000)) {
            self.entries = entries
            self.lifetimeLimit = lifetimeLimit
        }
    }
}

extension IETF.RFC.`10025`.Cookie.Store {

    public mutating func receive(
        _ cookie: IETF.RFC.`10025`.Set.Cookie.Received,
        from source: Source,
        at now: Time.Instant,
        isPublicSuffix: (String) -> Bool = { _ in false }
    ) throws(Refusal) {
        removeExpired(at: now)
        var entry = try self.entry(for: cookie, from: source, at: now, isPublicSuffix: isPublicSuffix)
        if !entry.secureOnly, !source.isSecure, entries.contains(where: { Self.shields($0, from: entry) }) {
            throw .overlaysSecureCookie
        }
        if entry.sameSite != IETF.RFC.`10025`.Set.Cookie.SameSite.none, !source.isSameSite {
            guard source.api == .http, source.isTopLevelNavigation else { throw .crossSite }
        }
        if entry.sameSite == IETF.RFC.`10025`.Set.Cookie.SameSite.none, !entry.secureOnly {
            throw .insecureSameSiteNone
        }
        try Self.checkPrefix(of: entry, hasPath: cookie.path != nil)
        if let index = entries.firstIndex(where: {
            $0.name == entry.name && $0.domain == entry.domain && $0.hostOnly == entry.hostOnly && $0.path == entry.path
        }) {
            if source.api == .nonHTTP, entries[index].httpOnly { throw .httpOnly }
            entry.created = entries[index].created
            entries.remove(at: index)
        }
        entries.append(entry)
        removeExpired(at: now)
    }

    private func entry(
        for cookie: IETF.RFC.`10025`.Set.Cookie.Received,
        from source: Source,
        at now: Time.Instant,
        isPublicSuffix: (String) -> Bool
    ) throws(Refusal) -> Entry {
        let name = cookie.name
        let value = cookie.value
        if name.isEmpty, value.isEmpty { throw .empty }
        if name.octets.contains(where: { $0.isForbiddenInCookie }) || value.octets.contains(where: { $0.isForbiddenInCookie }) {
            throw .controlCharacter
        }
        if name.utf8.count + value.utf8.count > 4096 { throw .tooLong }

        let expiry: Time.Instant
        let limit = now.advanced(clamping: lifetimeLimit)
        if let maxAge = cookie.maxAge {
            expiry =
                maxAge <= 0
                ? Time.Instant(secondsSinceUnixEpoch: .min)
                : min(now.advanced(clamping: .seconds(maxAge)), limit)
        } else if let expires = cookie.expires {
            expiry = min(expires, limit)
        } else {
            expiry = Time.Instant(secondsSinceUnixEpoch: .max)
        }

        var attribute = cookie.domain
        if let text = attribute?.description, !text.octets.allSatisfy({ $0.code != nil }) { throw .invalidDomain }
        let host = IETF.RFC.`10025`.Cookie.Host(source.host)
        if let text = attribute?.description, isPublicSuffix(text) {
            guard let host, host.description == text else { throw .publicSuffix }
            attribute = nil
        }
        guard let host else { throw .invalidHost }
        var domain = host
        if let attribute {
            guard let matched = host.domain(matching: attribute) else { throw .domainMismatch }
            domain = matched
        }

        if cookie.secure, !source.isSecure { throw .insecureSource }
        if source.api == .nonHTTP, cookie.httpOnly { throw .httpOnly }

        return Entry(
            name: name,
            value: value,
            expiry: expiry,
            domain: domain,
            path: cookie.path ?? IETF.RFC.`10025`.Cookie.Path(defaultFor: source.path.description),
            created: now,
            lastAccessed: now,
            isPersistent: cookie.maxAge != nil || cookie.expires != nil,
            hostOnly: attribute == nil,
            secureOnly: cookie.secure,
            httpOnly: cookie.httpOnly,
            sameSite: cookie.sameSite
        )
    }

    private static func shields(_ existing: Entry, from new: Entry) -> Bool {
        guard existing.name == new.name, existing.secureOnly else { return false }
        let isRelated =
            existing.domain.matches(domain: new.domain.description)
            || new.domain.matches(domain: existing.domain.description)
        return isRelated && existing.path.matches(requestPath: new.path.description)
    }

    private static func checkPrefix(of entry: Entry, hasPath: Bool) throws(Refusal) {
        if let prefix = IETF.RFC.`10025`.Cookie.Prefix(of: entry.name),
            !prefix.allows(
                secureOnly: entry.secureOnly ? .restricted : .unrestricted,
                hostOnly: entry.hostOnly ? .restricted : .unrestricted,
                path: hasPath ? entry.path : nil
            )
        {
            throw .unmetPrefix(prefix)
        }
        if entry.name.isEmpty, let prefix = IETF.RFC.`10025`.Cookie.Prefix(of: entry.value) {
            throw .unmetPrefix(prefix)
        }
    }

    public mutating func cookieString(
        for retrieval: Retrieval,
        at now: Time.Instant,
        isPublicSuffix: (String) -> Bool = { _ in false }
    ) -> String? {
        removeExpired(at: now)
        guard let host = IETF.RFC.`10025`.Cookie.Host(retrieval.host) else { return nil }
        let indices = entries.indices
            .filter { Self.answers(entries[$0], retrieval, from: host, at: now, isPublicSuffix: isPublicSuffix) }
            .sorted { left, right in
                let first = entries[left]
                let second = entries[right]
                let firstLength = first.path.description.utf8.count
                let secondLength = second.path.description.utf8.count
                if firstLength != secondLength { return firstLength > secondLength }
                return first.created < second.created
            }
        var result = ""
        for index in indices {
            entries[index].lastAccessed = now
            if !result.isEmpty { result += "; " }
            let entry = entries[index]
            if !entry.name.isEmpty { result += entry.name + "=" }
            result += entry.value
        }
        return indices.isEmpty ? nil : result
    }

    private static func answers(
        _ entry: Entry,
        _ retrieval: Retrieval,
        from host: IETF.RFC.`10025`.Cookie.Host,
        at now: Time.Instant,
        isPublicSuffix: (String) -> Bool
    ) -> Bool {
        if entry.hostOnly {
            guard host == entry.domain else { return false }
        } else {
            guard host.matches(domain: entry.domain.description), !isPublicSuffix(entry.domain.description) else { return false }
        }
        guard entry.path.matches(requestPath: retrieval.path.description) else { return false }
        if entry.secureOnly, !retrieval.isSecure { return false }
        if entry.httpOnly, retrieval.api == .nonHTTP { return false }
        guard entry.sameSite != IETF.RFC.`10025`.Set.Cookie.SameSite.none, !retrieval.isSameSite else { return true }
        guard retrieval.api == .http, entry.sameSite != .strict, retrieval.isTopLevel else { return false }
        if retrieval.isSafeMethod { return true }
        guard entry.sameSite == nil, let window = retrieval.laxAllowingUnsafe else { return false }
        return entry.created.duration(to: now) <= window
    }

    public mutating func removeExpired(at now: Time.Instant) {
        entries.removeAll { $0.expiry < now }
    }

    public mutating func endSession() {
        entries.removeAll { !$0.isPersistent }
    }

    public mutating func removeExcess(at now: Time.Instant, perDomain: Int = 50, total: Int = 3000) {
        removeExpired(at: now)
        evict(perDomain: perDomain) { !$0.secureOnly }
        evict(perDomain: perDomain) { _ in true }
        while entries.count > max(total, 0), let index = leastRecentlyUsed(where: { _ in true }) {
            entries.remove(at: index)
        }
    }

    private mutating func evict(perDomain: Int, where isCandidate: (Entry) -> Bool) {
        while true {
            var counts: [IETF.RFC.`10025`.Cookie.Host: Int] = [:]
            for entry in entries { counts[entry.domain, default: 0] += 1 }
            let index = leastRecentlyUsed { isCandidate($0) && counts[$0.domain, default: 0] > max(perDomain, 0) }
            guard let index else { return }
            entries.remove(at: index)
        }
    }

    private func leastRecentlyUsed(where isCandidate: (Entry) -> Bool) -> Int? {
        withoutActuallyEscaping(isCandidate) { isCandidate in
            entries.indices.lazy
                .filter { isCandidate(entries[$0]) }
                .min { entries[$0].lastAccessed < entries[$1].lastAccessed }
        }
    }
}
