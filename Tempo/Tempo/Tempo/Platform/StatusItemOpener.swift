//
//  StatusItemOpener.swift
//  Tempo
//

import AppKit

/// Otwiera panel z paska menu tak, jakby ktoś kliknął napis.
/// SwiftUI nie daje do tego API, a przycisk w pasku nie ma akcji,
/// więc wstawiamy do kolejki aplikacji zdarzenia myszy (down i up razem; samo
/// sendEvent(down) wchodzi w pętlę śledzenia myszy i czeka na up).
@MainActor
enum StatusItemOpener {
    static var isPanelVisible: Bool {
        NSApp.windows.contains { window in
            window.isVisible
                && window.level == .popUpMenu
                && !NSStringFromClass(type(of: window)).contains("StatusBar")
        }
    }

    static func openPanel() {
        guard !isPanelVisible, let button = statusButton(), let window = button.window else { return }
        NSApp.activate()
        let point = button.convert(NSPoint(x: button.bounds.midX, y: button.bounds.midY), to: nil)
        for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
            guard let event = NSEvent.mouseEvent(
                with: type,
                location: point,
                modifierFlags: [],
                timestamp: ProcessInfo.processInfo.systemUptime,
                windowNumber: window.windowNumber,
                context: nil,
                eventNumber: 0,
                clickCount: 1,
                pressure: 1
            ) else { return }
            NSApp.postEvent(event, atStart: false)
        }
    }

    private static func statusButton() -> NSStatusBarButton? {
        for window in NSApp.windows where NSStringFromClass(type(of: window)).contains("StatusBar") {
            if let button = findButton(in: window.contentView) { return button }
        }
        return nil
    }

    private static func findButton(in view: NSView?) -> NSStatusBarButton? {
        guard let view else { return nil }
        if let button = view as? NSStatusBarButton { return button }
        for subview in view.subviews {
            if let found = findButton(in: subview) { return found }
        }
        return nil
    }
}
