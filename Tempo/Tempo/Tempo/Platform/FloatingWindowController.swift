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

/// Pokazuje krzyżyk dopiero po najechaniu kursorem na okienko.
final class HoverContainerView: NSView {
    var onHoverChange: ((Bool) -> Void)?

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.forEach(removeTrackingArea)
        addTrackingArea(NSTrackingArea(
            rect: bounds,
            options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
            owner: self
        ))
    }

    override func mouseEntered(with event: NSEvent) { onHoverChange?(true) }
    override func mouseExited(with event: NSEvent) { onHoverChange?(false) }
}

@MainActor
final class FloatingWindowController: NSObject {
    private let panel: NSPanel
    private let defaults = UserDefaults.standard
    private var observers: [NSObjectProtocol] = []

    /// Okienko nie startuje razem z aplikacją: przy każdym uruchomieniu jest schowane.
    static func resetVisibilityOnLaunch(_ defaults: UserDefaults = .standard) {
        defaults.set(false, forKey: "showFloatingWindow")
    }

    init(engine: TimerEngine) {
        Self.resetVisibilityOnLaunch(UserDefaults.standard)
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

        let container = HoverContainerView(frame: NSRect(origin: .zero, size: size))
        container.wantsLayer = true
        container.layer?.backgroundColor = NSColor.black.cgColor
        container.layer?.cornerRadius = 18
        container.layer?.masksToBounds = true

        let hosting = DraggableHostingView(rootView: FloatingView(engine: engine))
        hosting.frame = container.bounds
        hosting.autoresizingMask = [.width, .height]
        container.addSubview(hosting)

        let symbol = NSImage(systemSymbolName: "xmark", accessibilityDescription: "close")
        let close = NSButton(image: symbol ?? NSImage(), target: self, action: #selector(closeWindow))
        close.isBordered = false
        close.imagePosition = .imageOnly
        close.symbolConfiguration = NSImage.SymbolConfiguration(pointSize: 8, weight: .bold)
        close.contentTintColor = NSColor.white.withAlphaComponent(0.7)
        close.frame = NSRect(x: 8, y: size.height - 22, width: 14, height: 14)
        close.autoresizingMask = [.minYMargin]
        close.alphaValue = 0
        container.addSubview(close)
        container.onHoverChange = { [weak close] hovering in
            NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.15
                close?.animator().alphaValue = hovering ? 1 : 0
            }
        }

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
