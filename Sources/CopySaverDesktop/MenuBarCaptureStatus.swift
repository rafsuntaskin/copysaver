import AppKit
import CopySaverDomain
import SwiftUI

enum MenuBarCaptureStatus: CaseIterable, Equatable {
    case capturing, paused, permissionNeeded, storageError, stopped, locked, unavailable, preview

    var indicator: Indicator {
        switch self {
        case .capturing: .on
        case .paused: .paused
        case .permissionNeeded, .storageError, .unavailable: .attention
        case .stopped, .locked, .preview: .stopped
        }
    }

    var label: String {
        let state: String = switch self {
        case .capturing: String(localized: "Capture on")
        case .paused: String(localized: "Paused")
        case .permissionNeeded: String(localized: "Clipboard permission needed")
        case .storageError: String(localized: "Storage error")
        case .stopped: String(localized: "Capture stopped")
        case .locked: String(localized: "Locked")
        case .unavailable: String(localized: "Library unavailable")
        case .preview: String(localized: "Sample data")
        }
        return "CopySaver, \(state)"
    }

    enum Indicator: CaseIterable { case on, paused, attention, stopped }
}

extension DesktopModel {
    var menuBarCaptureStatus: MenuBarCaptureStatus {
        if isPreview { return .preview }
        if phase == .failed { return .unavailable }
        switch captureConditions.availability {
        case .ready: return .capturing
        case .disabled, .paused: return .paused
        case .permissionNeeded: return .permissionNeeded
        case .storageUnavailable: return .storageError
        case .locked: return automaticallyOpensVault ? .stopped : .locked
        }
    }
}

struct MenuBarCaptureIcon: View {
    let indicator: MenuBarCaptureStatus.Indicator

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Image(systemName: "clipboard")
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(indicator == .stopped ? .secondary : .primary)
                .frame(width: 22, height: 22)
            if indicator == .stopped {
                Path { path in
                    path.move(to: CGPoint(x: 4, y: 19))
                    path.addLine(to: CGPoint(x: 18, y: 3))
                }.stroke(.secondary, style: StrokeStyle(lineWidth: 1.4, lineCap: .round))
            } else {
                ZStack {
                    Circle().fill(badgeColor)
                    Image(systemName: badgeSymbol)
                        .font(.system(size: 5.5, weight: .bold))
                        .foregroundStyle(Color(red: 0.10, green: 0.11, blue: 0.12))
                }.frame(width: 8.5, height: 8.5).padding(.trailing, 1).padding(.bottom, 1)
            }
        }.frame(width: 22, height: 22).accessibilityHidden(true)
    }

    private var badgeColor: Color {
        switch indicator {
        case .on: Color(nsColor: .systemGreen)
        case .paused: Color(nsColor: .systemYellow)
        case .attention: Color(nsColor: .systemOrange)
        case .stopped: .secondary
        }
    }
    private var badgeSymbol: String {
        switch indicator {
        case .on: "power"
        case .paused: "pause.fill"
        case .attention: "exclamationmark"
        case .stopped: "slash.circle"
        }
    }
}

@MainActor struct MenuBarStatusContent: View {
    let model: DesktopModel
    let publish: (MenuBarCaptureStatus) -> Void

    var body: some View {
        let status = model.menuBarCaptureStatus
        MenuBarCaptureIcon(indicator: status.indicator)
            .onChange(of: status, initial: true) { _, value in publish(value) }
    }
}

/// SwiftUI observes the existing model, including changes while the menu is closed.
/// The native status button owns input and accessibility; this view only draws.
@MainActor final class MenuBarStatusHostingView: NSHostingView<MenuBarStatusContent> {
    override func hitTest(_ point: NSPoint) -> NSView? { nil }

    @discardableResult static func install(on button: NSStatusBarButton, model: DesktopModel) -> MenuBarStatusHostingView {
        let publish: (MenuBarCaptureStatus) -> Void = { [weak button] status in
            button?.toolTip = status.label
            button?.setAccessibilityLabel(status.label)
        }
        publish(model.menuBarCaptureStatus)
        let view = MenuBarStatusHostingView(rootView: MenuBarStatusContent(model: model, publish: publish))
        view.setAccessibilityElement(false)
        view.translatesAutoresizingMaskIntoConstraints = false
        button.image = nil
        button.addSubview(view)
        NSLayoutConstraint.activate([
            view.centerXAnchor.constraint(equalTo: button.centerXAnchor),
            view.centerYAnchor.constraint(equalTo: button.centerYAnchor),
            view.widthAnchor.constraint(equalToConstant: 22),
            view.heightAnchor.constraint(equalToConstant: 22),
        ])
        return view
    }
}
