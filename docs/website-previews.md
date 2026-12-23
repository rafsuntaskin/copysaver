# Website preview caching, privacy and security

CopySaver previews the selected ordinary public HTTPS link in the active Library. It does not preview every copied URL. Records marked Sensitive, Focus mode, sample data, hidden/inactive presentation and disabled previews are excluded.

A fresh encrypted cache hit reuses the title, description and thumbnail without contacting the site or DNS. A miss fetches metadata and optionally an image. Default reuse is **72 hours from fetch**, with no extension on access. Shorter Cache-Control `max-age` values and `Age` apply; `no-store`, `no-cache` and `private` responses are not persisted. Page, accepted image and redirect responses can shorten or prevent reuse. Expired previews are fetched again when selected; failures do not show stale cached content.

## Stored data and clearing

The optional sidecar next to the vault uses the current vault key and a separate authenticated vault/cache/version identity with fresh AES-GCM nonces. The complete URL, metadata, thumbnail and timestamp payload is encrypted before disk I/O. Filenames are generic; raw HTML, cookies, credentials and plaintext URL indexes are never cached. The main vault records/Keychain formats and protection profiles are unchanged.

The cache holds up to 64 URLs and 8 MiB of encoded payload; old entries are evicted as needed. URL queries are part of identity. Expiry controls reuse, and expired entries are pruned on writes; replacement, temporary files or backups may retain old ciphertext. This is not secure deletion or a portable backup guarantee. Key loss affects cached data too.

**Settings → Privacy & Storage → Clear website preview cache** removes cached previews and keeps saved text. The inline cache-error state offers the same action. Explicit record deletion, clear history, sensitive snippet saves and vault reset also invalidate the cache. Normal metadata refresh/capture does not flush the cache. Turning automatic previews off stops preview access and requests; use Clear to remove existing ciphertext. Sleep/Hide stops requests and clears presentation/key access while retaining encrypted cache data for later reuse.

Cache corruption or authentication/read/write failure preserves the existing file and saved records, fails that preview closed, and offers Clear. It does not silently refetch or write plaintext. Corruption in the primary vault still follows the existing lock/preservation policy.

## A malicious link

Previewing is **not a malware or phishing check**. A site can supply deceptive titles/images or track requests. On a miss the website/image host receives your IP and requested URL, even if you never open it in a browser. Only records explicitly marked Sensitive are guaranteed to be excluded; heuristics cannot recognize every secret or malicious URL.

CopySaver does not run HTML, JavaScript, forms, plugins or embedded browser content. It extracts bounded literal metadata and re-encodes an image thumbnail using macOS ImageIO. Page bytes are limited to 256 KiB, image downloads to 1 MiB, decoded input to 8,388,608 pixels/8,192 per dimension, and output thumbnails to 640 pixels/1 MiB. HTTPS uses normal certificate verification; other authentication challenges are rejected. Requests have time/redirect bounds, with no cookies, stored credentials or persistent HTTP cache.

These controls reduce exposure, not eliminate it. Native parsers have had security vulnerabilities; keep macOS updated. See [Apple's security advisory](https://support.apple.com/en-us/128067). The existing public-address checks resolve DNS before URLSession connects and are **not connection-time IP pinning**. DNS changes/rebinding can undermine that preflight check; [OWASP describes this limitation](https://cheatsheetseries.owasp.org/cheatsheets/Server_Side_Request_Forgery_Prevention_Cheat_Sheet.html). App Sandbox is not a complete outgoing-network isolation policy.

For untrusted links, turn automatic previews off. Open in browser is always explicit and follows the full saved URL; a cached preview does not establish that the destination is safe or unchanged.

## Validation boundary

Synthetic tests cover encrypted persistence, TTL/limits/query identity, source/sensitive/lock/cancellation checks, corruption preservation, privacy directives and no-network cache hits. They do not prove immunity to parser bugs, complete network isolation, malware detection, VoiceOver completion or clean-Mac acceptance. Network and native usability gates remain in [spec.md](../spec.md).
