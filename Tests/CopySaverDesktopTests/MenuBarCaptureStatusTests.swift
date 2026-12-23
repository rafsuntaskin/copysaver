import AppKit
import CopySaverDomain
@testable import CopySaverDesktop
import CopySaverPlatform
import CopySaverVault
import SwiftUI
import Testing

private actor MenuBarTestVault: DesktopVaultAccess {
    var records: [VaultRecord]
    var failSettings = false
    init(paused: Bool = false, enabled: Bool = true) throws {
        records = [try VaultRecord(.settings(VaultSettings(captureEnabled: enabled, manuallyPaused: paused)))]
    }
    func prepare() -> Bool { true }
    func create() {}
    func unlock() -> [VaultRecord] { records }
    func lock() {}
    func save(_ record: VaultRecord) -> [VaultRecord] { records.append(record); return records }
    func delete(_ id: UUID) -> [VaultRecord] { records.removeAll { $0.id == id }; return records }
    func authenticateSensitiveAccess() {}
    func failSettingsWrites() { failSettings = true }
    func updateSettings(_ settings: VaultSettings, confirmed: Bool) throws -> [VaultRecord] {
        if failSettings { throw VaultError.storageFailure }
        records = [try VaultRecord(.settings(settings))]
        return records
    }
}

@MainActor @Test func menuBarStatusFollowsCapturePermissionPauseAndLifecycle() async throws {
    let model = DesktopModel(service: try MenuBarTestVault(), clipboard: nil, automaticallyOpensVault: true)
    #expect(model.menuBarCaptureStatus == .stopped)
    model.start(); await model.finishPendingOperations()
    #expect(model.menuBarCaptureStatus == .permissionNeeded)
    model.clipboardPermission = .allowed
    #expect(model.menuBarCaptureStatus == .capturing)
    model.toggleCapturePause(); await model.finishPendingOperations()
    #expect(model.menuBarCaptureStatus == .paused)
    model.clipboardPermission = .denied
    #expect(model.menuBarCaptureStatus == .paused)
    model.toggleCapturePause(); await model.finishPendingOperations()
    #expect(model.menuBarCaptureStatus == .permissionNeeded)
    model.clipboardPermission = .allowed
    #expect(model.menuBarCaptureStatus == .capturing)
    model.setCleanupReview(true)
    #expect(model.menuBarCaptureStatus == .paused)
    model.setCleanupReview(false)
    model.suspend(for: .sleep); await model.finishPendingOperations()
    #expect(model.menuBarCaptureStatus == .stopped)
    model.resume(from: .sleep); await model.finishPendingOperations()
    #expect(model.menuBarCaptureStatus == .capturing)
    model.lock(); await model.finishPendingOperations()
    #expect(model.menuBarCaptureStatus == .stopped)
}

@MainActor @Test(arguments: [false, true])
func menuBarStatusHandlesLegacyPauseAndFailedSettingsWrites(paused: Bool) async throws {
    let vault = try MenuBarTestVault(paused: paused, enabled: !paused)
    let model = DesktopModel(service: vault, clipboard: nil, automaticallyOpensVault: true)
    model.clipboardPermission = .allowed
    model.start(); await model.finishPendingOperations()
    #expect(model.menuBarCaptureStatus == (paused ? .paused : .capturing))
    await vault.failSettingsWrites()
    model.toggleCapturePause(); await model.finishPendingOperations()
    #expect(model.menuBarCaptureStatus == (paused ? .paused : .storageError))
    #expect(!model.captureConditions.canCapture)
}

@MainActor @Test func menuBarStatusNeverShowsCaptureOnForPreviewOrUnavailableLibrary() async throws {
    let preview = DesktopModel(service: nil, clipboard: nil, preview: true)
    #expect(preview.menuBarCaptureStatus == .preview)
    #expect(preview.menuBarCaptureStatus.indicator == .stopped)
    let unavailable = DesktopModel(service: nil, clipboard: nil, automaticallyOpensVault: true)
    unavailable.start(); await unavailable.finishPendingOperations()
    #expect(unavailable.menuBarCaptureStatus == .unavailable)
    #expect(unavailable.menuBarCaptureStatus.indicator == .attention)
    let protected = DesktopModel(service: try MenuBarTestVault(), clipboard: nil)
    protected.start(); await protected.finishPendingOperations()
    #expect(protected.menuBarCaptureStatus == .locked)
}

@MainActor @Test(.enabled(if: ProcessInfo.processInfo.environment["COPY_SAVER_RENDER_UI"] == "1"))
func renderMenuBarCaptureStatus() throws {
    let directory = URL(filePath: FileManager.default.currentDirectoryPath).appendingPathComponent(".build/ui-review")
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    for scheme in [ColorScheme.light, .dark] {
        let name = scheme == .light ? "light" : "dark"
        let icons = HStack(spacing: 40) {
            ForEach(Array(MenuBarCaptureStatus.Indicator.allCases.enumerated()), id: \.offset) { _, indicator in
                MenuBarCaptureIcon(indicator: indicator)
            }
        }.padding(20).background(Color(nsColor: .windowBackgroundColor))
        try render(icons, scheme: scheme, size: NSSize(width: 280, height: 62), to: directory.appendingPathComponent("menu-bar-status-\(name).png"))
    }
}

@MainActor @Test(.enabled(if: ProcessInfo.processInfo.environment["COPY_SAVER_RENDER_UI"] == "1"))
func menuBarStatusUpdatesWithoutOpeningMenuAndPreservesButtonInput() async throws {
    _ = NSApplication.shared
    let model = DesktopModel(service: try MenuBarTestVault(), clipboard: nil, automaticallyOpensVault: true)
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    defer { NSStatusBar.system.removeStatusItem(item); model.lock() }
    let button = try #require(item.button)
    let menu = NSMenu()
    menu.addItem(NSMenuItem(title: "Synthetic menu item", action: nil, keyEquivalent: ""))
    item.menu = menu
    let host = MenuBarStatusHostingView.install(on: button, model: model)
    func expectLabel(_ status: MenuBarCaptureStatus) async throws {
        let deadline = ContinuousClock.now.advanced(by: .seconds(3))
        while button.toolTip != status.label && ContinuousClock.now < deadline {
            host.layoutSubtreeIfNeeded()
            try await Task.sleep(for: .milliseconds(10))
        }
        #expect(button.toolTip == status.label)
        #expect(button.accessibilityLabel() == status.label)
    }
    try await expectLabel(.stopped)
    model.start(); await model.finishPendingOperations()
    try await expectLabel(.permissionNeeded)
    model.clipboardPermission = .allowed
    try await expectLabel(.capturing)
    model.toggleCapturePause(); await model.finishPendingOperations()
    try await expectLabel(.paused)
    model.toggleCapturePause(); await model.finishPendingOperations()
    try await expectLabel(.capturing)
    model.suspend(for: .sleep); await model.finishPendingOperations()
    try await expectLabel(.stopped)
    model.resume(from: .sleep); await model.finishPendingOperations()
    try await expectLabel(.capturing)
    #expect(item.menu === menu)
    let point = button.convert(NSPoint(x: button.bounds.midX, y: button.bounds.midY), to: button.superview)
    #expect(button.hitTest(point) === button)
}
