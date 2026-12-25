import Foundation

public enum WebsitePreviewCacheFailure: Error, Equatable, Sendable {
    case unavailable, invalidEntry, ineligibleRecord
}

public enum WebsitePreviewCachePolicy {
    public static let retention: TimeInterval = 3 * 24 * 60 * 60
    public static let maximumEntries = 64
    public static let maximumBytes = 8 * 1_024 * 1_024
}

/// Complete payload is encrypted; URLs, timestamps and thumbnails are never indexes.
public struct CachedWebsitePreview: Codable, Equatable, Sendable {
    public let url: String
    public let title: String?
    public let summary: String?
    public let image: Data?
    public let host: String
    public let fetchedAt: Date
    public let lifetime: TimeInterval

    public init(url: String, title: String?, summary: String?, image: Data?, host: String, fetchedAt: Date, lifetime: TimeInterval = WebsitePreviewCachePolicy.retention) throws {
        self.url = url; self.title = title; self.summary = summary
        self.image = image; self.host = host; self.fetchedAt = fetchedAt; self.lifetime = lifetime
        try validate()
    }

    public func validate() throws {
        guard url.utf8.count <= 8_192, let parsed = URL(string: url), parsed.scheme?.lowercased() == "https",
              parsed.absoluteString.utf8.elementsEqual(url.utf8), parsed.host() != nil,
              !host.isEmpty, host.utf8.count <= 253,
              (title?.utf8.count ?? 0) <= 262_144, (summary?.utf8.count ?? 0) <= 262_144,
              (image?.count ?? 0) <= 1_048_576,
              title != nil || summary != nil || image != nil,
              fetchedAt.timeIntervalSince1970.isFinite, lifetime.isFinite, lifetime > 0, lifetime <= WebsitePreviewCachePolicy.retention else { throw WebsitePreviewCacheFailure.invalidEntry }
    }

    public func isFresh(at now: Date) -> Bool {
        let age = now.timeIntervalSince(fetchedAt)
        return age >= 0 && age < lifetime
    }
}
