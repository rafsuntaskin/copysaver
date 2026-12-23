import AppKit
import SwiftUI
import CopySaverDomain
@testable import CopySaverDesktop
import CopySaverPlatform
import CopySaverVault
import CryptoKit
import Foundation
import os
import Testing

private struct PreviewIntegrationKey: VaultKeyProvider {
    let key: SymmetricKey
    func loadKey(for vaultID: UUID) -> SymmetricKey { key }
}

private actor PreviewIntegrationGate {
    private var continuation: CheckedContinuation<Void, Never>?
    private var requested = false
    func wait() async { await withCheckedContinuation { continuation = $0; requested = true } }
    func waitUntilRequested() async throws {
        let deadline = ContinuousClock.now.advanced(by: .seconds(3))
        while !requested {
            guard ContinuousClock.now < deadline else { throw WebsitePreviewCacheFailure.unavailable }
            try await Task.sleep(for: .milliseconds(1))
        }
    }
    func release() { continuation?.resume(); continuation = nil }
}

private actor PreviewIntegrationLoader: WebsitePreviewLoading {
    var calls = 0
    let cacheLifetime: TimeInterval
    let gate: PreviewIntegrationGate?
    init(cacheLifetime: TimeInterval = WebsitePreviewCachePolicy.retention, gate: PreviewIntegrationGate? = nil) { self.gate = gate; self.cacheLifetime = cacheLifetime }
    func load(_ url: URL) async -> WebsitePreview {
        calls += 1
        await gate?.wait()
        return WebsitePreview(title: "Synthetic page \(calls)", summary: "Synthetic plain-text metadata", image: nil, host: "example.com", cacheLifetime: cacheLifetime)
    }
}

private actor PreviewIntegrationVault: DesktopVaultAccess {
    let vault: VaultSession
    let key: SymmetricKey
    var access: VaultAccess?
    var cacheReads = 0
    var cacheWrites = 0
    let writeGate: PreviewIntegrationGate?
    let readGate: PreviewIntegrationGate?
    init(vault: VaultSession, key: SymmetricKey, writeGate: PreviewIntegrationGate?, readGate: PreviewIntegrationGate?) { self.vault = vault; self.key = key; self.writeGate = writeGate; self.readGate = readGate }
    func prepare() -> Bool { true }
    func create() {}
    func unlock() async throws -> [VaultRecord] {
        access = try await vault.unlock(using: PreviewIntegrationKey(key: key))
        return try await vault.records(access: access!)
    }
    func lock() async { access = nil; await vault.lock() }
    func authenticateSensitiveAccess() {}
    func save(_ record: VaultRecord) async throws -> [VaultRecord] {
        let access = try #require(access)
        let sensitive = if case .snippet(let snippet) = record.payload { snippet.isSensitive } else { false }
        return try await vault.update(access: access, invalidatingPreviewCache: sensitive) { records, _ in records.filter { $0.id != record.id } + [record] }
    }
    func delete(_ id: UUID) async throws -> [VaultRecord] {
        let access = try #require(access)
        try await vault.apply(saving: [], deleting: [id], access: access, invalidatingPreviewCache: true)
        return try await vault.records(access: access)
    }
    func updateSettings(_ settings: VaultSettings, confirmed: Bool) async throws -> [VaultRecord] {
        let access = try #require(access)
        return try await vault.update(access: access) { records, _ in
            records.filter { if case .settings = $0.payload { false } else { true } } + [try VaultRecord(.settings(settings))]
        }
    }
    func cachedWebsitePreview(url: String, recordID: UUID, content: String, now: Date) async throws -> CachedWebsitePreview? {
        cacheReads += 1
        await readGate?.wait()
        return try await vault.cachedWebsitePreview(url: url, recordID: recordID, content: content, now: now, access: #require(access))
    }
    func cacheWebsitePreview(_ preview: CachedWebsitePreview, recordID: UUID, content: String, now: Date) async throws {
        let access = try #require(access)
        await writeGate?.wait()
        try await vault.cacheWebsitePreview(preview, recordID: recordID, content: content, now: now, access: access)
        cacheWrites += 1
    }
    func clearWebsitePreviewCache() async throws { try await vault.clearWebsitePreviewCache(access: #require(access)) }
}

private final class PreviewIntegrationFixture {
    let directory = FileManager.default.temporaryDirectory.appendingPathComponent("copysaver-preview-integration-\(UUID())")
    let date = Date(timeIntervalSince1970: 1_700_000_000)
    let link: VaultRecord
    let other: VaultRecord
    let sensitive: VaultRecord
    var cacheURL: URL { directory.appendingPathComponent("vault.sqlite.website-previews.cache") }
    init() throws {
        link = try VaultRecord(.snippet(Snippet(name: "Synthetic link", body: "https://example.com/docs?source=synthetic", createdAt: date, updatedAt: date)))
        other = try VaultRecord(.snippet(Snippet(name: "Synthetic other", body: "Ordinary synthetic text", createdAt: date, updatedAt: date)))
        sensitive = try VaultRecord(.snippet(Snippet(name: "Synthetic sensitive", body: "https://example.com/private", isSensitive: true, createdAt: date, updatedAt: date)))
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
    }
    deinit { try? FileManager.default.removeItem(at: directory) }
    func service(writeGate: PreviewIntegrationGate? = nil, readGate: PreviewIntegrationGate? = nil) async throws -> PreviewIntegrationVault {
        let key = SymmetricKey(size: .bits256)
        let vault = try VaultSession.create(at: directory.appendingPathComponent("vault.sqlite"), key: key)
        let access = try await vault.unlock(using: PreviewIntegrationKey(key: key))
        try await vault.apply(saving: [link, other, sensitive, try VaultRecord(.settings(VaultSettings(captureEnabled: true)))], access: access)
        await vault.lock()
        return PreviewIntegrationVault(vault: vault, key: key, writeGate: writeGate, readGate: readGate)
    }
}

@MainActor @Test func websitePreviewCacheReusesAcrossNavigationRelaunchAndExpiresAtThreeDays() async throws {
    let fixture = try PreviewIntegrationFixture()
    let service = try await fixture.service()
    let loader = PreviewIntegrationLoader()
    let clock = OSAllocatedUnfairLock(initialState: fixture.date)
    let model = DesktopModel(service: service, clipboard: nil, automaticallyOpensVault: true, websitePreviewLoader: loader, previewClock: { clock.withLock { $0 } })
    model.section = .snippets; model.start(); await model.finishPendingOperations()
    model.selectRecord(fixture.link.id)
    await model.loadWebsitePreview()?.value
    #expect(await loader.calls == 1 && FileManager.default.fileExists(atPath: fixture.cacheURL.path))
    model.selectRecord(fixture.other.id); model.selectRecord(fixture.link.id)
    await model.loadWebsitePreview()?.value
    #expect(await loader.calls == 1)
    model.lock(); await model.finishPendingOperations()
    let relaunched = DesktopModel(service: service, clipboard: nil, automaticallyOpensVault: true, websitePreviewLoader: loader, previewClock: { clock.withLock { $0 } })
    relaunched.section = .snippets; relaunched.start(); await relaunched.finishPendingOperations()
    relaunched.selectRecord(fixture.link.id)
    let almostExpired = fixture.date.addingTimeInterval(WebsitePreviewCachePolicy.retention - 1)
    clock.withLock { $0 = almostExpired }
    await relaunched.loadWebsitePreview()?.value
    #expect(await loader.calls == 1)
    relaunched.selectRecord(fixture.other.id); relaunched.selectRecord(fixture.link.id)
    let expired = fixture.date.addingTimeInterval(WebsitePreviewCachePolicy.retention)
    clock.withLock { $0 = expired }
    await relaunched.loadWebsitePreview()?.value
    #expect(await loader.calls == 2)
    guard case .loaded(let preview) = relaunched.websitePreviewState else { Issue.record("Missing refreshed preview"); return }
    #expect(preview.title == "Synthetic page 2")
}

@MainActor @Test func websitePreviewCacheEligibilityAndExplicitClearPreserveSavedText() async throws {
    let fixture = try PreviewIntegrationFixture()
    let service = try await fixture.service()
    let loader = PreviewIntegrationLoader()
    let model = DesktopModel(service: service, clipboard: nil, automaticallyOpensVault: true, websitePreviewLoader: loader)
    model.section = .snippets; model.start(); await model.finishPendingOperations()
    model.selectRecord(fixture.sensitive.id)
    #expect(model.loadWebsitePreview() == nil)
    model.selectRecord(fixture.link.id); model.isFocusPresented = true
    #expect(model.loadWebsitePreview() == nil)
    model.isFocusPresented = false; model.setWebsitePreviewsEnabled(false); await model.finishPendingOperations()
    #expect(model.loadWebsitePreview() == nil)
    #expect(await loader.calls == 0)
    #expect(await service.cacheReads == 0)
    model.setWebsitePreviewsEnabled(true); await model.finishPendingOperations()
    await model.loadWebsitePreview()?.value
    #expect(await loader.calls == 1)
    let records = model.records
    model.clearWebsitePreviewCache(); await model.finishPendingOperations()
    #expect(!FileManager.default.fileExists(atPath: fixture.cacheURL.path) && model.records == records)
    await model.loadWebsitePreview()?.value
    #expect(await loader.calls == 2)
}

@MainActor @Test func websitePreviewCacheFailureDoesNotContactWebsiteOrResetLibrary() async throws {
    let fixture = try PreviewIntegrationFixture()
    let service = try await fixture.service()
    let loader = PreviewIntegrationLoader()
    let model = DesktopModel(service: service, clipboard: nil, automaticallyOpensVault: true, websitePreviewLoader: loader)
    model.section = .snippets; model.start(); await model.finishPendingOperations(); model.selectRecord(fixture.link.id)
    try Data("Synthetic corrupt cache".utf8).write(to: fixture.cacheURL)
    await model.loadWebsitePreview()?.value
    #expect(model.websitePreviewState == .cacheUnavailable && model.phase == .unlocked)
    #expect(await loader.calls == 0 && model.records.contains(fixture.link))
    #expect(try Data(contentsOf: fixture.cacheURL) == Data("Synthetic corrupt cache".utf8))
    model.clearWebsitePreviewCache(); await model.finishPendingOperations()
    await model.loadWebsitePreview()?.value
    #expect(await loader.calls == 1)
}

@MainActor @Test(arguments: ["selection", "lock", "sensitive"])
func websitePreviewCacheRejectsLateNetworkResults(boundary: String) async throws {
    let fixture = try PreviewIntegrationFixture()
    let service = try await fixture.service()
    let gate = PreviewIntegrationGate()
    let loader = PreviewIntegrationLoader(gate: gate)
    let model = DesktopModel(service: service, clipboard: nil, automaticallyOpensVault: true, websitePreviewLoader: loader)
    model.section = .snippets; model.start(); await model.finishPendingOperations(); model.selectRecord(fixture.link.id)
    let pending = try #require(model.loadWebsitePreview())
    try await gate.waitUntilRequested()
    switch boundary {
    case "selection": model.selectRecord(fixture.other.id)
    case "lock": model.lock(); await model.finishPendingOperations()
    default:
        model.editSelection(); await model.finishPendingOperations()
        model.draftSensitive = true; model.saveDraft(); await model.finishPendingOperations()
    }
    await gate.release(); await pending.value
    #expect(await service.cacheWrites == 0)
    #expect(!FileManager.default.fileExists(atPath: fixture.cacheURL.path))
    #expect(model.websitePreviewState == .idle)
}

@MainActor @Test func websitePreviewCacheClearRejectsAnAlreadyPendingCacheWrite() async throws {
    let fixture = try PreviewIntegrationFixture()
    let gate = PreviewIntegrationGate()
    let service = try await fixture.service(writeGate: gate)
    let model = DesktopModel(service: service, clipboard: nil, automaticallyOpensVault: true, websitePreviewLoader: PreviewIntegrationLoader())
    model.section = .snippets; model.start(); await model.finishPendingOperations(); model.selectRecord(fixture.link.id)
    let pending = try #require(model.loadWebsitePreview())
    try await gate.waitUntilRequested()
    model.clearWebsitePreviewCache(); await model.finishPendingOperations()
    await gate.release(); await pending.value
    #expect(await service.cacheWrites == 0)
    #expect(!FileManager.default.fileExists(atPath: fixture.cacheURL.path))
}


@MainActor @Test func websitePreviewCacheDoesNotPersistNoStoreResponses() async throws {
    let fixture = try PreviewIntegrationFixture()
    let service = try await fixture.service()
    let loader = PreviewIntegrationLoader(cacheLifetime: 0)
    let model = DesktopModel(service: service, clipboard: nil, automaticallyOpensVault: true, websitePreviewLoader: loader)
    model.section = .snippets; model.start(); await model.finishPendingOperations(); model.selectRecord(fixture.link.id)
    await model.loadWebsitePreview()?.value
    guard case .loaded = model.websitePreviewState else { Issue.record("No-store response should still display"); return }
    #expect(await service.cacheWrites == 0)
    #expect(!FileManager.default.fileExists(atPath: fixture.cacheURL.path))
    model.selectRecord(fixture.other.id); model.selectRecord(fixture.link.id)
    await model.loadWebsitePreview()?.value
    #expect(await loader.calls == 2)
}


@MainActor @Test func websitePreviewCacheMissCannotStartNetworkAfterOpeningFocus() async throws {
    let fixture = try PreviewIntegrationFixture()
    let gate = PreviewIntegrationGate()
    let service = try await fixture.service(readGate: gate)
    let loader = PreviewIntegrationLoader()
    let model = DesktopModel(service: service, clipboard: nil, automaticallyOpensVault: true, websitePreviewLoader: loader)
    model.section = .snippets; model.start(); await model.finishPendingOperations(); model.selectRecord(fixture.link.id)
    let pending = try #require(model.loadWebsitePreview())
    try await gate.waitUntilRequested()
    model.isFocusPresented = true
    await gate.release(); await pending.value
    #expect(await loader.calls == 0)
    #expect(model.websitePreviewState == .idle)
    #expect(!FileManager.default.fileExists(atPath: fixture.cacheURL.path))
}

@MainActor @Test(.enabled(if: ProcessInfo.processInfo.environment["COPY_SAVER_RENDER_UI"] == "1"))
func renderWebsitePreviewCacheControls() async throws {
    let fixture = try PreviewIntegrationFixture()
    let service = try await fixture.service()
    let model = DesktopModel(service: service, clipboard: nil, automaticallyOpensVault: true)
    model.section = .settings; model.start(); await model.finishPendingOperations()
    let directory = URL(filePath: FileManager.default.currentDirectoryPath).appendingPathComponent(".build/ui-review")
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    for scheme in [ColorScheme.light, .dark] {
        let name = scheme == .light ? "light" : "dark"
        try render(LibraryPrivacySection(model: model).font(.system(size: 13)).padding(24)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading).background(Color(nsColor: .windowBackgroundColor)),
                   scheme: scheme, size: NSSize(width: 610, height: 480), to: directory.appendingPathComponent("preview-cache-settings-\(name).png"))
        try render(ContentPreviewView(preview: TextContentPreview.classify("https://example.com/docs"), original: "https://example.com/docs", canOpenLink: false,
            websiteState: .cacheUnavailable, websitePreviewsEnabled: true, automaticPreviewActive: false, copy: { _, _ in }).padding(24).background(Color(nsColor: .windowBackgroundColor)),
                   scheme: scheme, size: NSSize(width: 520, height: 420), to: directory.appendingPathComponent("preview-cache-error-\(name).png"))
    }
}
