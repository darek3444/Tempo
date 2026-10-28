//
//  FloatingWindowController.swift
//  Tempo
//

import AppKit
import SwiftUI

/// Okienko ma tylko licznik i tytuł, więc cała jego powierzchnia służy do przeciągania.
/// Krzyżyk jest osobnym przyciskiem AppKit nad nią, żeby dostawał kliknięcia.
final class DraggableHostingView<Content: View>: NSHostingView<Content> {
    override var mouseDownCanMoveWindow: Bool { true }
}

@MainActor
final class FloatingWindowController: NSObject {
    private let panel: NSPanel
    private let defaults = UserDefaults.standard
    private var observers: [NSObjectProtocol] = []

    init(engine: TimerEngine) {
        let size = NSSize(width: FloatingView.size.width, height: FloatingView.size.height)
        panel = NSPanel(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        super.init()

        panel.level = .floating
        panel.isFloatingPanel = true
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.appearance = NSAppearance(named: .darkAqua)
        panel.isMovableByWindowBackground = true

        let container = NSView(frame: NSRect(origin: .zero, size: size))
        container.wantsLayer = true
        container.layer?.backgroundColor = NSColor.black.cgColor
        container.layer?.cornerRadius = 22
        container.layer?.masksToBounds = true

        let hosting = DraggableHostingView(rootView: FloatingView(engine: engine))
        hosting.frame = container.bounds
        hosting.autoresizingMask = [.width, .height]
        container.addSubview(hosting)

        let symbol = NSImage(systemSymbolName: "xmark", accessibilityDescription: "close")
        let close = NSButton(image: symbol ?? NSImage(), target: self, action: #selector(closeWindow))
        close.isBordered = false
        close.imagePosition = .imageOnly
        close.symbolConfiguration = NSImage.SymbolConfiguration(pointSize: 9, weight: .bold)
        close.contentTintColor = NSColor.white.withAlphaComponent(0.6)
        close.frame = NSRect(x: 10, y: size.height - 26, width: 16, height: 16)
        close.autoresizingMask = [.minYMargin]
        container.addSubview(close)

        panel.contentView = container
        panel.setFrameOrigin(initialOrigin(for: size))

        observers.append(NotificationCenter.default.addObserver(
            forName: NSWindow.didMoveNotification, object: panel, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.savePosition() }
        })
        observers.append(NotificationCenter.default.addObserver(
            forName: UserDefaults.didChangeNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.syncVisibility() }
        })
        syncVisibility()
    }

    @objc private func closeWindow() {
        defaults.set(false, forKey: "showFloatingWindow")
    }

    private func syncVisibility() {
        let wanted = defaults.object(forKey: "showFloatingWindow") as? Bool ?? true
        if wanted && !panel.isVisible {
            panel.orderFrontRegardless()
        } else if !wanted && panel.isVisible {
            panel.orderOut(nil)
        }
    }

    private func savePosition() {
        defaults.set(Double(panel.frame.origin.x), forKey: "floatingWindowX")
        defaults.set(Double(panel.frame.origin.y), forKey: "floatingWindowY")
    }

    private func initialOrigin(for size: NSSize) -> NSPoint {
        if let x = defaults.object(forKey: "floatingWindowX") as? Double,
           let y = defaults.object(forKey: "floatingWindowY") as? Double {
            let saved = NSRect(origin: NSPoint(x: x, y: y), size: size)
            if NSScreen.screens.contains(where: { $0.visibleFrame.intersects(saved) }) {
                return saved.origin
            }
        }
        let area = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
        return NSPoint(x: area.maxX - size.width - 24, y: area.maxY - size.height - 24)
    }
}
