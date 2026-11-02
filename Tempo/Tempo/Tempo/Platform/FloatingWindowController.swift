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

/// Niewidoczny uchwyt w rogu okienka: przeciągnięcie zmienia rozmiar. Pozycję myszy czyta z ekranu
/// (a nie z okna), bo okno samo się przy tym przesuwa i zmienia rozmiar.
final class ResizeHandleView: NSView {
    static let size: CGFloat = 16

    let corner: FloatingCorner
    var onBegan: (() -> Void)?
    var onDrag: ((CGSize) -> Void)?
    private var startMouse = NSPoint.zero

    init(corner: FloatingCorner) {
        self.corner = corner
        super.init(frame: .zero)
    }

    required init?(coder: NSCoder) { nil }

    override var mouseDownCanMoveWindow: Bool { false }

    private var cursor: NSCursor {
        let position: NSCursor.FrameResizePosition = switch corner {
        case .topLeft: .topLeft
        case .topRight: .topRight
        case .bottomLeft: .bottomLeft
        case .bottomRight: .bottomRight
        }
        return NSCursor.frameResize(position: position, directions: .all)
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.forEach(removeTrackingArea)
        addTrackingArea(NSTrackingArea(
            rect: bounds,
            options: [.cursorUpdate, .activeAlways, .inVisibleRect],
            owner: self
        ))
    }

    override func cursorUpdate(with event: NSEvent) { cursor.set() }

    override func mouseDown(with event: NSEvent) {
        startMouse = NSEvent.mouseLocation
        onBegan?()
    }

    override func mouseDragged(with event: NSEvent) {
        let now = NSEvent.mouseLocation
        onDrag?(CGSize(width: now.x - startMouse.x, height: now.y - startMouse.y))
    }
}

@MainActor
final class FloatingWindowController: NSObject {
    private(set) static var shared: FloatingWindowController?

    private let panel: NSPanel
    private let container: HoverContainerView
    private let closeButton: NSButton
    private let fullscreenButton: NSButton
    private let defaults = UserDefaults.standard
    private var observers: [NSObjectProtocol] = []
    private var handles: [ResizeHandleView] = []
    private var dragStartFrame = NSRect.zero
    private var dragStartScale = 1.0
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
        fullscreenButton = NSButton(
            image: NSImage(systemSymbolName: "arrow.up.left.and.arrow.down.right", accessibilityDescription: Strings.menuFullScreen) ?? NSImage(),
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
        makeHandles()

        closeButton.target = self
        closeButton.action = #selector(closeWindow)
        closeButton.isBordered = false
        closeButton.imagePosition = .imageOnly
        closeButton.contentTintColor = NSColor.white.withAlphaComponent(0.7)
        closeButton.autoresizingMask = [.minYMargin]
        closeButton.alphaValue = 0
        applyCloseButtonLayout()
        container.addSubview(closeButton)

        fullscreenButton.target = self
        fullscreenButton.action = #selector(openFullscreen)
        fullscreenButton.isBordered = false
        fullscreenButton.imagePosition = .imageOnly
        fullscreenButton.contentTintColor = NSColor.white.withAlphaComponent(0.7)
        fullscreenButton.autoresizingMask = [.minYMargin, .minXMargin]
        fullscreenButton.alphaValue = 0
        applyCloseButtonLayout()
        container.addSubview(fullscreenButton)

        container.onHoverChange = { [weak closeButton, weak fullscreenButton] hovering in
            NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.15
                closeButton?.animator().alphaValue = hovering ? 1 : 0
                fullscreenButton?.animator().alphaValue = hovering ? 1 : 0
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
        let size = FloatingMetrics.size(scale: newScale)
        let old = panel.frame
        apply(
            scale: newScale,
            frame: NSRect(x: old.minX, y: old.maxY - size.height, width: size.width, height: size.height)
        )
    }

    private func apply(scale newScale: Double, frame: NSRect) {
        scale = newScale
        panel.setFrame(frame, display: true)
        container.layer?.cornerRadius = FloatingMetrics.cornerRadius(scale: newScale)
        applyCloseButtonLayout()
        layoutHandles()
    }

    /// Zapamiętuje stan okienka w chwili chwycenia rogu. Cała zmiana rozmiaru liczy się od niego.
    func beginResize() {
        dragStartFrame = panel.frame
        dragStartScale = scale
    }

    /// Zmiana rozmiaru przeciągnięciem rogu: przeciwległy róg zostaje na miejscu, skala trafia do ustawień.
    func resizeDrag(corner: FloatingCorner, delta: CGSize) {
        let result = FloatingResize.result(
            startFrame: dragStartFrame,
            startScale: dragStartScale,
            corner: corner,
            deltaX: delta.width,
            deltaY: delta.height
        )
        defaults.set(result.scale, forKey: "floatingWindowScale")
        apply(scale: result.scale, frame: result.frame)
    }

    var handleCorners: [FloatingCorner] { handles.map(\.corner) }

    private func makeHandles() {
        for corner in FloatingCorner.allCases {
            let handle = ResizeHandleView(corner: corner)
            handle.onBegan = { [weak self] in
                MainActor.assumeIsolated { self?.beginResize() }
            }
            handle.onDrag = { [weak self] delta in
                MainActor.assumeIsolated { self?.resizeDrag(corner: corner, delta: delta) }
            }
            container.addSubview(handle)
            handles.append(handle)
        }
        layoutHandles()
    }

    private func layoutHandles() {
        let size = panel.frame.size
        let edge = ResizeHandleView.size
        for handle in handles {
            let x = handle.corner.isLeft ? 0 : size.width - edge
            let y = handle.corner.isTop ? size.height - edge : 0
            handle.frame = NSRect(x: x, y: y, width: edge, height: edge)
        }
    }

    private func applyCloseButtonLayout() {
        let height = FloatingMetrics.size(scale: scale).height
        closeButton.frame = FloatingMetrics.closeFrame(scale: scale, windowHeight: height)
        closeButton.symbolConfiguration = NSImage.SymbolConfiguration(pointSize: 8 * scale, weight: .bold)
        fullscreenButton.frame = FloatingMetrics.fullscreenButtonFrame(scale: scale, windowSize: CGSize(width: panel.frame.width, height: height))
        fullscreenButton.symbolConfiguration = NSImage.SymbolConfiguration(pointSize: 8 * scale, weight: .bold)
    }

    @objc private func openFullscreen() {
        FullscreenWindowController.shared?.show()
    }

    /// Ekran, na którym leży okienko (pełny ekran otwiera się tam, gdzie pracujesz).
    var currentScreen: NSScreen? { panel.screen }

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
