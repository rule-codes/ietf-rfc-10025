# ietf-rfc-10025

An independent implementation of IETF RFC 10025. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you need HTTP cookies as RFC 10025 defines them: the header fields, their parsing and the user agent's cookie store.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence).

Only this package's own tests cover it: no public test program and no public test data does.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-10025", branch: "main")`
- `.product(name: "IETF RFC 10025", package: "ietf-rfc-10025")`

## Products

- `IETF RFC 10025` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_10025

- `IETF.RFC.10025` (enum)
- `IETF.RFC.10025.Cookie` (struct)
- `IETF.RFC.10025.Cookie.Date` (struct)
- `IETF.RFC.10025.Cookie.Domain` (struct)
- `IETF.RFC.10025.Cookie.Error` (enum)
- `IETF.RFC.10025.Cookie.Host` (struct)
- `IETF.RFC.10025.Cookie.Name` (struct)
- `IETF.RFC.10025.Cookie.Name.Error` (enum)
- `IETF.RFC.10025.Cookie.Pair` (struct)
- `IETF.RFC.10025.Cookie.Pair.Error` (enum)
- `IETF.RFC.10025.Cookie.Path` (struct)
- `IETF.RFC.10025.Cookie.Prefix` (enum)
- `IETF.RFC.10025.Cookie.Store` (struct)
- `IETF.RFC.10025.Cookie.Store.API` (enum)
- `IETF.RFC.10025.Cookie.Store.Entry` (struct)
- `IETF.RFC.10025.Cookie.Store.Refusal` (enum)
- `IETF.RFC.10025.Cookie.Store.Retrieval` (struct)
- `IETF.RFC.10025.Cookie.Store.Source` (struct)
- `IETF.RFC.10025.Set` (enum)
- `IETF.RFC.10025.Set.Cookie` (struct)
- `IETF.RFC.10025.Set.Cookie.Error` (enum)
- `IETF.RFC.10025.Set.Cookie.Received` (struct)
- `IETF.RFC.10025.Set.Cookie.Received.Error` (enum)
- `IETF.RFC.10025.Set.Cookie.SameSite` (enum)

## Left out

- Sections 1, 2.1, 2.2, 2.3, 3, 3.2, 3.2.1, 3.2.2 and 3.2.2.1 and appendix A: advice that code cannot carry out. Introduction, conventions, terms, guidance on which requirements to implement and the list of changes: nothing to run.
- Section 5.3: advice that code cannot carry out. Whether to ignore a header for its status code or a cookie policy is the caller's, which holds the response.
- Sections 6.2, 7, 7.1, 7.3, 7.4, 8.1, 8.2, 8.3, 8.4, 8.5, 8.6, 8.7, 8.8.1, 8.8.2, 8.8.3, 8.8.4, 8.8.5 and 8.8.6: advice that code cannot carry out. Advice on API design, privacy, user controls and security for those who build servers and user agents.
- Sections 9.3 and 9.3.1: advice that code cannot carry out. How IANA registers further attribute names.
- Sections 5.2, 5.2.1, 5.2.2, 5.2.2.1 and 5.2.2.2: in another package: rule-codes/whatwg-html: documents, workers and their origins are HTML's; the cookie store takes the same-site status as an input.
- Sections 9.1 and 9.2: in another package: rule-codes/ietf-rfc-9110 holds the field names Cookie and Set-Cookie.

## Notice

The notices of third-party material are in [NOTICE.md](NOTICE.md).
