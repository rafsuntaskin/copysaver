import AppKit
import SwiftUI

struct CopyFeedbackView: View {
    var body: some View {
        Label("Copied to clipboard", systemImage: "checkmark.circle.fill")
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(.primary)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(nsColor: .windowBackgroundColor), in: RoundedRectangle(cornerRadius: 12))
            .overlay { RoundedRectangle(cornerRadius: 12).strokeBorder(Color(nsColor: .separatorColor), lineWidth: 0.5) }
    }
}

@MainActor private final class CopyFeedbackPanel: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

/// Generic confirmation only. Never receives record text, names, or identifiers.
@MainActor final class CopyFeedbackController {
    private(set) var panel: NSPanel?
    private var dismissal: Task<Void, Never>?

    func show(near focusFrame: NSRect) {
        hide()
        if panel == nil {
            let panel = CopyFeedbackPanel(contentRect: NSRect(x: 0, y: 0, width: 244, height: 48),
                                          styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
            panel.title = "Copied to clipboard"
            panel.level = .floating
            panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient, .ignoresCycle]
            panel.hidesOnDeactivate = false
            panel.ignoresMouseEvents = true
            panel.isExcludedFromWindowsMenu = true
            panel.isReleasedWhenClosed = false
            panel.isOpaque = false
            panel.backgroundColor = .clear
            panel.hasShadow = true
            panel.contentView = NSHostingView(rootView: AppearanceRoot(content: CopyFeedbackView()))
            self.panel = panel
        }
        guard let panel else { return }
        let center = NSPoint(x: focusFrame.midX, y: focusFrame.midY)
        let screen = NSScreen.screens.first { NSMouseInRect(center, $0.frame, false) } ?? NSScreen.main
        if let screen {
            let visible = screen.visibleFrame.insetBy(dx: 20, dy: 20)
            panel.setFrameOrigin(NSPoint(
                x: min(max(visible.minX, focusFrame.midX - panel.frame.width / 2), visible.maxX - panel.frame.width),
                y: min(max(visible.minY, focusFrame.minY - panel.frame.height - 12), visible.maxY - panel.frame.height)))
        }
        // No app activation, key-window request, input interception, or motion.
        panel.orderFrontRegardless()
        NSAccessibility.post(element: panel, notification: .announcementRequested, userInfo: [
            .announcement: String(localized: "Copied to clipboard"),
            .priority: NSAccessibilityPriorityLevel.high.rawValue,
        ])
        dismissal = Task { [weak self] in
            do { try await Task.sleep(for: .milliseconds(1_600)) } catch { return }
            guard !Task.isCancelled else { return }
            self?.hide()
        }
    }

    func hide() {
        dismissal?.cancel()
        dismissal = nil
        panel?.orderOut(nil)
    }
}
