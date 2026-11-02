//
//  OptionsMenu.swift
//  Tempo
//

import AppKit

/// Menu `...` z własnymi wierszami: systemowe menu podświetla na kolor akcentu,
/// a tu chcemy białe podświetlenie, bez nagłówka na górze.
@MainActor
enum OptionsMenu {
    enum Entry {
        case item(title: String, checked: Bool, action: () -> Void)
        case separator
    }

    static func makeMenu(_ entries: [Entry]) -> NSMenu {
        let menu = NSMenu()
        menu.autoenablesItems = false
        menu.appearance = NSAppearance(named: .darkAqua)
        for entry in entries {
            switch entry {
            case .separator:
                menu.addItem(.separator())
            case let .item(title, checked, action):
                let item = NSMenuItem()
                item.view = MenuRowView(title: title, checked: checked, onSelect: action)
                menu.addItem(item)
            }
        }
        return menu
    }

    static func show(engine: TimerEngine) {
        let defaults = UserDefaults.standard
        let floatingShown = defaults.object(forKey: "showFloatingWindow") as? Bool ?? true
        let menu = makeMenu([
            .item(title: Strings.menuTimer, checked: engine.mode == .timer) { engine.setMode(.timer) },
            .item(title: Strings.menuStopwatch, checked: engine.mode == .stopwatch) { engine.setMode(.stopwatch) },
            .separator,
            .item(title: Strings.menuShowFloatingWindow, checked: floatingShown) {
                defaults.set(!floatingShown, forKey: "showFloatingWindow")
            },
            .item(title: Strings.menuFullScreen, checked: false) { FullscreenWindowController.shared?.show() },
            .item(title: Strings.menuSettings, checked: false) { AppActions.openSettings() },
            .separator,
            .item(title: Strings.menuQuit, checked: false) { AppActions.quit() },
        ])
        menu.popUp(positioning: nil, at: NSEvent.mouseLocation, in: nil)
    }
}

private final class MenuRowView: NSView {
    private let title: String
    private let checked: Bool
    private let onSelect: () -> Void
    private var hovering = false { didSet { needsDisplay = true } }

    init(title: String, checked: Bool, onSelect: @escaping () -> Void) {
        self.title = title
        self.checked = checked
        self.onSelect = onSelect
        super.init(frame: NSRect(x: 0, y: 0, width: 200, height: 26))
    }

    required init?(coder: NSCoder) { nil }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.forEach(removeTrackingArea)
        addTrackingArea(NSTrackingArea(
            rect: bounds,
            options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
            owner: self
        ))
    }

    override func mouseEntered(with event: NSEvent) { hovering = true }
    override func mouseExited(with event: NSEvent) { hovering = false }

    override func mouseUp(with event: NSEvent) {
        enclosingMenuItem?.menu?.cancelTracking()
        let action = onSelect
        DispatchQueue.main.async { action() }
    }

    override func draw(_ dirtyRect: NSRect) {
        if hovering {
            NSColor.white.withAlphaComponent(0.92).setFill()
            NSBezierPath(roundedRect: bounds.insetBy(dx: 6, dy: 1), xRadius: 6, yRadius: 6).fill()
        }
        let color: NSColor = hovering ? .black : .white
        let attributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 13),
            .foregroundColor: color,
        ]
        let textY = (bounds.height - 16) / 2
        if checked {
            NSAttributedString(string: "✓", attributes: attributes).draw(at: NSPoint(x: 14, y: textY))
        }
        NSAttributedString(string: title, attributes: attributes).draw(at: NSPoint(x: 34, y: textY))
    }
}
