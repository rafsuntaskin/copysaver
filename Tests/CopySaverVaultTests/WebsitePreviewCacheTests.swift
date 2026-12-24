import CopySaverDomain
@testable import CopySaverVault
import CryptoKit
import Foundation
import Testing

private struct PreviewKey: VaultKeyProvider {
    let key: SymmetricKey
    func loadKey(for vaultID: UUID) -> SymmetricKey { key }
}

private final class PreviewCacheFixture {
    let directory = FileManager.default.temporaryDirectory.appendingPathComponent("copysaver-preview-cache-\(UUID())")
    var url: URL { directory.appendingPathComponent("vault.sqlite") }
    var cacheURL: URL { url.appendingPathExtension("website-previews.cache") }
    init() throws { try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700]) }
    deinit { try? FileManager.default.removeItem(at: directory) }
}

private let previewDate = Date(timeIntervalSince1970: 1_700_000_000)
private let previewURL = "https://example.com/cache?token=synthetic-preview-canary"
private func previewRecord(url: String = previewURL) throws -> VaultRecord {
    try VaultRecord(.history(HistoryItem(text: url, firstSeenAt: previewDate, lastSeenAt: previewDate)))
}
private func cachedPreview(url: String = previewURL, date: Date = previewDate, image: Data? = nil) throws -> CachedWebsitePreview {
    try CachedWebsitePreview(url: url, title: "Synthetic preview title canary", summary: "Synthetic preview summary canary", image: image, host: "example.com", fetchedAt: date)
}

@Test func websitePreviewCacheEncryptsPersistsAndExpiresWithoutSlidingTTL() async throws {
    let fixture = try PreviewCacheFixture()
    let key = SymmetricKey(size: .bits256)
    let vault = try VaultSession.create(at: fixture.url, key: key)
    let access = try await vault.unlock(using: PreviewKey(key: key))
    let record = try previewRecord()
    try await vault.apply(saving: [record], access: access)
    let preview = try cachedPreview(image: Data("Synthetic thumbnail canary".utf8))
    try await vault.cacheWebsitePreview(preview, recordID: record.id, content: previewURL, now: previewDate, access: access)
    let firstCiphertext = try Data(contentsOf: fixture.cacheURL)
    for canary in [previewURL, preview.title!, preview.summary!, preview.host, "Synthetic thumbnail canary"] {
        #expect(firstCiphertext.range(of: Data(canary.utf8)) == nil)
    }
    let permissions = try FileManager.default.attributesOfItem(atPath: fixture.cacheURL.path)[.posixPermissions] as? NSNumber
    #expect(permissions?.intValue == 0o600)
    #expect(try fixture.cacheURL.resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup == true)
    try await vault.cacheWebsitePreview(preview, recordID: record.id, content: previewURL, now: previewDate, access: access)
    #expect(try Data(contentsOf: fixture.cacheURL) != firstCiphertext)
    let almostExpired = previewDate.addingTimeInterval(WebsitePreviewCachePolicy.retention - 1)
    #expect(try await vault.cachedWebsitePreview(url: previewURL, recordID: record.id, content: previewURL, now: almostExpired, access: access) == preview)
    #expect(try await vault.cachedWebsitePreview(url: previewURL, recordID: record.id, content: previewURL, now: previewDate.addingTimeInterval(WebsitePreviewCachePolicy.retention), access: access) == nil)
    #expect(try await vault.cachedWebsitePreview(url: previewURL, recordID: record.id, content: previewURL, now: previewDate.addingTimeInterval(-1), access: access) == nil)
    await vault.lock()
    await #expect(throws: VaultError.locked) { try await vault.cachedWebsitePreview(url: previewURL, recordID: record.id, content: previewURL, now: previewDate, access: access) }
    let reopened = try VaultSession.open(at: fixture.url)
    let reopenedAccess = try await reopened.unlock(using: PreviewKey(key: key))
    #expect(try await reopened.cachedWebsitePreview(url: previewURL, recordID: record.id, content: previewURL, now: previewDate, access: reopenedAccess) == preview)
    try await reopened.clearWebsitePreviewCache(access: reopenedAccess)
    #expect(!FileManager.default.fileExists(atPath: fixture.cacheURL.path))
    #expect(try await reopened.records(access: reopenedAccess) == [record])
}

@Test func websitePreviewCacheRejectsSensitiveStaleAndDeletedSources() async throws {
    let fixture = try PreviewCacheFixture()
    let key = SymmetricKey(size: .bits256)
    let vault = try VaultSession.create(at: fixture.url, key: key)
    let access = try await vault.unlock(using: PreviewKey(key: key))
    let record = try VaultRecord(.snippet(Snippet(name: "Synthetic URL", body: previewURL, createdAt: previewDate, updatedAt: previewDate)))
    try await vault.apply(saving: [record], access: access)
    let preview = try cachedPreview()
    try await vault.cacheWebsitePreview(preview, recordID: record.id, content: previewURL, now: previewDate, access: access)
    let privateRecord = try VaultRecord(.snippet(Snippet(id: record.id, name: "Synthetic URL", body: previewURL, isSensitive: true, createdAt: previewDate, updatedAt: previewDate)))
    try await vault.apply(saving: [privateRecord], access: access, invalidatingPreviewCache: true)
    #expect(!FileManager.default.fileExists(atPath: fixture.cacheURL.path))
    await #expect(throws: WebsitePreviewCacheFailure.ineligibleRecord) { try await vault.cachedWebsitePreview(url: previewURL, recordID: record.id, content: previewURL, now: previewDate, access: access) }
    await #expect(throws: WebsitePreviewCacheFailure.ineligibleRecord) { try await vault.cacheWebsitePreview(preview, recordID: record.id, content: previewURL, now: previewDate, access: access) }
    try await vault.apply(saving: [record], access: access)
    await #expect(throws: WebsitePreviewCacheFailure.ineligibleRecord) { try await vault.cacheWebsitePreview(preview, recordID: record.id, content: "stale synthetic text", now: previewDate, access: access) }
    try await vault.apply(saving: [], deleting: [record.id], access: access)
    await #expect(throws: WebsitePreviewCacheFailure.ineligibleRecord) { try await vault.cacheWebsitePreview(preview, recordID: record.id, content: previewURL, now: previewDate, access: access) }
    #expect(!FileManager.default.fileExists(atPath: fixture.cacheURL.path))
}

@Test func websitePreviewCacheKeepsQueriesSeparateAndEvictsOldestAtEntryLimit() async throws {
    let fixture = try PreviewCacheFixture()
    let key = SymmetricKey(size: .bits256)
    let vault = try VaultSession.create(at: fixture.url, key: key)
    let access = try await vault.unlock(using: PreviewKey(key: key))
    var records: [VaultRecord] = []
    for index in 0...WebsitePreviewCachePolicy.maximumEntries { records.append(try previewRecord(url: "https://example.com/?q=\(index)")) }
    try await vault.apply(saving: records, access: access)
    for (index, record) in records.enumerated() {
        guard case .history(let item) = record.payload else { return }
        let now = previewDate.addingTimeInterval(Double(index))
        try await vault.cacheWebsitePreview(cachedPreview(url: item.text, date: now), recordID: record.id, content: item.text, now: now, access: access)
    }
    let now = previewDate.addingTimeInterval(65)
    #expect(try await vault.cachedWebsitePreview(url: "https://example.com/?q=0", recordID: records[0].id, content: "https://example.com/?q=0", now: now, access: access) == nil)
    #expect(try await vault.cachedWebsitePreview(url: "https://example.com/?q=1", recordID: records[1].id, content: "https://example.com/?q=1", now: now, access: access)?.url == "https://example.com/?q=1")
    #expect(try Data(contentsOf: fixture.cacheURL).count <= WebsitePreviewCachePolicy.maximumBytes + 128)
}

@Test func websitePreviewCacheCorruptionAndCrossVaultCopiesPreserveCoreAndCache() async throws {
    let fixture = try PreviewCacheFixture()
    let other = try PreviewCacheFixture()
    let key = SymmetricKey(size: .bits256)
    let vault = try VaultSession.create(at: fixture.url, key: key)
    let access = try await vault.unlock(using: PreviewKey(key: key))
    let record = try previewRecord()
    try await vault.apply(saving: [record], access: access)
    try await vault.cacheWebsitePreview(cachedPreview(), recordID: record.id, content: previewURL, now: previewDate, access: access)
    let bytes = try Data(contentsOf: fixture.cacheURL)
    let otherVault = try VaultSession.create(at: other.url, key: key)
    let otherAccess = try await otherVault.unlock(using: PreviewKey(key: key))
    try await otherVault.apply(saving: [record], access: otherAccess)
    try bytes.write(to: other.cacheURL)
    await #expect(throws: WebsitePreviewCacheFailure.unavailable) { try await otherVault.cachedWebsitePreview(url: previewURL, recordID: record.id, content: previewURL, now: previewDate, access: otherAccess) }
    #expect(try Data(contentsOf: other.cacheURL) == bytes)
    #expect(try await otherVault.records(access: otherAccess) == [record])
    var corrupt = bytes; corrupt[corrupt.count - 1] ^= 1
    try corrupt.write(to: fixture.cacheURL)
    await #expect(throws: WebsitePreviewCacheFailure.unavailable) { try await vault.cachedWebsitePreview(url: previewURL, recordID: record.id, content: previewURL, now: previewDate, access: access) }
    #expect(try Data(contentsOf: fixture.cacheURL) == corrupt)
    #expect(try await vault.records(access: access) == [record])
}

@Test func websitePreviewCacheEnforcesByteBudgetAndCancellation() async throws {
    let fixture = try PreviewCacheFixture()
    let key = SymmetricKey(size: .bits256)
    let vault = try VaultSession.create(at: fixture.url, key: key)
    let access = try await vault.unlock(using: PreviewKey(key: key))
    var records: [VaultRecord] = []
    for index in 0..<8 { records.append(try previewRecord(url: "https://example.com/large?item=\(index)")) }
    try await vault.apply(saving: records, access: access)
    let image = Data(repeating: 65, count: 1_048_576)
    for (index, record) in records.enumerated() {
        guard case .history(let item) = record.payload else { return }
        let now = previewDate.addingTimeInterval(Double(index))
        try await vault.cacheWebsitePreview(cachedPreview(url: item.text, date: now, image: image), recordID: record.id, content: item.text, now: now, access: access)
    }
    #expect(try Data(contentsOf: fixture.cacheURL).count <= WebsitePreviewCachePolicy.maximumBytes + 128)
    #expect(try await vault.cachedWebsitePreview(url: "https://example.com/large?item=0", recordID: records[0].id, content: "https://example.com/large?item=0", now: previewDate.addingTimeInterval(8), access: access) == nil)
    let original = try Data(contentsOf: fixture.cacheURL)
    let gate = PreviewWriteGate()
    let pending = Task {
        await gate.wait()
        try await vault.cacheWebsitePreview(cachedPreview(url: "https://example.com/large?item=0"), recordID: records[0].id, content: "https://example.com/large?item=0", now: previewDate, access: access)
    }
    await gate.waitUntilRequested()
    pending.cancel()
    await gate.release()
    await #expect(throws: CancellationError.self) { try await pending.value }
    #expect(try Data(contentsOf: fixture.cacheURL) == original)
}

private actor PreviewWriteGate {
    private var continuation: CheckedContinuation<Void, Never>?
    private var waiters: [CheckedContinuation<Void, Never>] = []
    func wait() async {
        await withCheckedContinuation { continuation in
            self.continuation = continuation
            waiters.forEach { $0.resume() }; waiters = []
        }
    }
    func waitUntilRequested() async {
        if continuation != nil { return }
        await withCheckedContinuation { waiters.append($0) }
    }
    func release() { continuation?.resume(); continuation = nil }
}
