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

/// Pokazuje krzyżyk dopiero po najechaniu kursorem na okienko i przyjmuje szczypanie do zmiany rozmiaru.
final class HoverContainerView: NSView {
    var onHoverChange: ((Bool) -> Void)?
    var onMagnify: ((CGFloat) -> Void)?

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
    override func magnify(with event: NSEvent) { onMagnify?(event.magnification) }
}

@MainActor
final class FloatingWindowController: NSObject {
    private(set) static var shared: FloatingWindowController?

    private let panel: NSPanel
    private let container: HoverContainerView
    private let closeButton: NSButton
    private let defaults = UserDefaults.standard
    private var observers: [NSObjectProtocol] = []
    private(set) var scale: Double

    var windowSize: CGSize { panel.frame.size }

    /// Okienko nie startuje razem z aplikacją: przy każdym uruchomieniu jest schowane.
    static func resetVisibilityOnLaunch(_ defaults: UserDefaults = .standard) {
        defaults.set(false, forKey: "showFloatingWindow")
    }

    private static func storedScale(_ defaults: UserDefaults) -> Double {
        FloatingMetrics.clamp(defaults.object(forKey: "floatingWindowScale") as? Double ?? 1.0)
    }

    init(engine: TimerEngine) {
        Self.resetVisibilityOnLaunch(UserDefaults.standard)
        let scale = Self.storedScale(UserDefaults.standard)
        let size = FloatingMetrics.size(scale: scale)
        let nsSize = NSSize(width: size.width, height: size.height)

        panel = NSPanel(
            contentRect: NSRect(origin: .zero, size: nsSize),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        container = HoverContainerView(frame: NSRect(origin: .zero, size: nsSize))
        closeButton = NSButton(
            image: NSImage(systemSymbolName: "xmark", accessibilityDescription: "close") ?? NSImage(),
            target: nil,
            action: nil
        )
        self.scale = scale
        super.init()
        Self.shared = self

        panel.level = .floating
        panel.isFloatingPanel = true
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.appearance = NSAppearance(named: .darkAqua)
        panel.isMovableByWindowBackground = true

        container.wantsLayer = true
        container.layer?.backgroundColor = NSColor.black.cgColor
        container.layer?.cornerRadius = FloatingMetrics.cornerRadius(scale: scale)
        container.layer?.masksToBounds = true

        let hosting = DraggableHostingView(rootView: FloatingView(engine: engine))
        hosting.frame = container.bounds
        hosting.autoresizingMask = [.width, .height]
        container.addSubview(hosting)

        closeButton.target = self
        closeButton.action = #selector(closeWindow)
        closeButton.isBordered = false
        closeButton.imagePosition = .imageOnly
        closeButton.contentTintColor = NSColor.white.withAlphaComponent(0.7)
        closeButton.autoresizingMask = [.minYMargin]
        closeButton.alphaValue = 0
        applyCloseButtonLayout()
        container.addSubview(closeButton)

        container.onHoverChange = { [weak closeButton] hovering in
            NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.15
                closeButton?.animator().alphaValue = hovering ? 1 : 0
            }
        }
        container.onMagnify = { [weak self] magnification in
            MainActor.assumeIsolated { self?.handleMagnify(magnification) }
        }

        panel.contentView = container
        panel.setFrameOrigin(initialOrigin(for: nsSize))

        observers.append(NotificationCenter.default.addObserver(
            forName: NSWindow.didMoveNotification, object: panel, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.savePosition() }
        })
        observers.append(NotificationCenter.default.addObserver(
            forName: UserDefaults.didChangeNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.applyScale()
                self?.syncVisibility()
            }
        })
        syncVisibility()
    }

    /// Ustawia skalę (z ograniczeniem do dozwolonego zakresu), zapisuje ją i od razu zmienia rozmiar okna.
    func setScale(_ newScale: Double) {
        defaults.set(FloatingMetrics.clamp(newScale), forKey: "floatingWindowScale")
        applyScale()
    }

    func handleMagnify(_ magnification: CGFloat) {
        setScale(scale * (1 + Double(magnification)))
    }

    /// Zmienia rozmiar okna na zapisany w ustawieniach. Lewy górny róg zostaje na miejscu.
    private func applyScale() {
        let newScale = Self.storedScale(defaults)
        guard abs(newScale - scale) > 0.001 else { return }
        scale = newScale
        let size = FloatingMetrics.size(scale: newScale)
        let old = panel.frame
        panel.setFrame(
            NSRect(x: old.minX, y: old.maxY - size.height, width: size.width, height: size.height),
            display: true
        )
        container.layer?.cornerRadius = FloatingMetrics.cornerRadius(scale: newScale)
        applyCloseButtonLayout()
    }

    private func applyCloseButtonLayout() {
        let height = FloatingMetrics.size(scale: scale).height
        closeButton.frame = FloatingMetrics.closeFrame(scale: scale, windowHeight: height)
        closeButton.symbolConfiguration = NSImage.SymbolConfiguration(pointSize: 8 * scale, weight: .bold)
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
