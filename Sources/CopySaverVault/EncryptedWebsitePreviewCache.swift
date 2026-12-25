import CopySaverDomain
import CryptoKit
import Darwin
import Foundation

/// Owned by VaultSession. Never retains a key or decrypted entries between calls.
final class EncryptedWebsitePreviewCache {
    private struct Payload: Codable {
        let version: Int
        let entries: [CachedWebsitePreview]
    }
    private static let header = Data("CopySaver.WebsitePreviewCache.v1\n".utf8)
    let url: URL
    private let vaultID: UUID

    init(vaultURL: URL, vaultID: UUID) {
        url = vaultURL.appendingPathExtension("website-previews.cache")
        self.vaultID = vaultID
    }

    func lookup(_ requestedURL: String, now: Date, key: SymmetricKey) throws -> CachedWebsitePreview? {
        try read(key: key).first { $0.url.utf8.elementsEqual(requestedURL.utf8) && $0.isFresh(at: now) }
    }

    func store(_ entry: CachedWebsitePreview, now: Date, key: SymmetricKey) throws {
        try entry.validate()
        var entries = try read(key: key).filter { $0.isFresh(at: now) && !$0.url.utf8.elementsEqual(entry.url.utf8) }
        entries.append(entry)
        entries.sort { $0.fetchedAt < $1.fetchedAt }
        while entries.count > WebsitePreviewCachePolicy.maximumEntries { entries.removeFirst() }
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .millisecondsSince1970
        var plaintext = try encoder.encode(Payload(version: 1, entries: entries))
        while plaintext.count > WebsitePreviewCachePolicy.maximumBytes && entries.count > 1 {
            entries.removeFirst()
            plaintext = try encoder.encode(Payload(version: 1, entries: entries))
        }
        guard plaintext.count <= WebsitePreviewCachePolicy.maximumBytes else { throw WebsitePreviewCacheFailure.invalidEntry }
        try Task.checkCancellation()
        do {
            guard let sealed = try AES.GCM.seal(plaintext, using: key, authenticating: associatedData).combined else {
                throw WebsitePreviewCacheFailure.unavailable
            }
            let ciphertext = Self.header + sealed
            try Task.checkCancellation()
            let temporary = url.deletingLastPathComponent().appendingPathComponent("preview-cache-\(UUID()).tmp")
            defer { try? FileManager.default.removeItem(at: temporary) }
            guard FileManager.default.createFile(atPath: temporary.path, contents: ciphertext, attributes: [.posixPermissions: 0o600]) else {
                throw WebsitePreviewCacheFailure.unavailable
            }
            var values = URLResourceValues(); values.isExcludedFromBackup = true
            var temporaryURL = temporary; try temporaryURL.setResourceValues(values)
            try Task.checkCancellation()
            guard Darwin.rename(temporary.path, url.path) == 0 else { throw WebsitePreviewCacheFailure.unavailable }
        } catch is CancellationError { throw CancellationError() }
        catch { throw WebsitePreviewCacheFailure.unavailable }
    }

    func clear() throws {
        guard FileManager.default.fileExists(atPath: url.path) else { return }
        do { try FileManager.default.removeItem(at: url) }
        catch { throw WebsitePreviewCacheFailure.unavailable }
    }

    private var associatedData: Data {
        Data("CopySaver.WebsitePreviewCache|\(vaultID.uuidString.lowercased())|website-previews|1".utf8)
    }

    private func read(key: SymmetricKey) throws -> [CachedWebsitePreview] {
        try Task.checkCancellation()
        guard FileManager.default.fileExists(atPath: url.path) else { return [] }
        do {
            let file = try FileHandle(forReadingFrom: url)
            defer { try? file.close() }
            let limit = Self.header.count + 28 + WebsitePreviewCachePolicy.maximumBytes
            let bytes = try file.read(upToCount: limit + 1) ?? Data()
            guard bytes.count <= limit, bytes.starts(with: Self.header) else { throw WebsitePreviewCacheFailure.unavailable }
            let box = try AES.GCM.SealedBox(combined: bytes.dropFirst(Self.header.count))
            let plaintext = try AES.GCM.open(box, using: key, authenticating: associatedData)
            let decoder = JSONDecoder(); decoder.dateDecodingStrategy = .millisecondsSince1970
            let payload = try decoder.decode(Payload.self, from: plaintext)
            guard payload.version == 1, payload.entries.count <= WebsitePreviewCachePolicy.maximumEntries,
                  Set(payload.entries.map(\.url)).count == payload.entries.count else { throw WebsitePreviewCacheFailure.unavailable }
            for entry in payload.entries { try entry.validate() }
            try Task.checkCancellation()
            return payload.entries
        } catch is CancellationError { throw CancellationError() }
        catch { throw WebsitePreviewCacheFailure.unavailable }
    }
}
