//
//  FloatingScaleTests.swift
//  TempoTests
//

import AppKit
import Testing
@testable import Tempo

struct FloatingMetricsTests {
    @Test func scaleIsClampedToAllowedRange() {
        #expect(FloatingMetrics.clamp(0.1) == 0.6)
        #expect(FloatingMetrics.clamp(1) == 1)
        #expect(FloatingMetrics.clamp(9) == 3)
    }

    @Test func baseScaleGivesBaseSize() {
        let size = FloatingMetrics.size(scale: 1)
        #expect(size.width == 140 && size.height == 58)
    }

    @Test func sizeGrowsAndShrinksProportionally() {
        let double = FloatingMetrics.size(scale: 2)
        #expect(double.width == 280 && double.height == 116)
        let small = FloatingMetrics.size(scale: 0.6)
        #expect(small.width == 84 && small.height == 35)
        let tooBig = FloatingMetrics.size(scale: 10)
        #expect(tooBig.width == 420)
    }

    @Test func fontsRadiusAndPaddingScaleTogether() {
        #expect(FloatingMetrics.counterFont(scale: 2) == 66)
        #expect(FloatingMetrics.titleFont(scale: 2) == 20)
        #expect(FloatingMetrics.cornerRadius(scale: 2) == 36)
        #expect(FloatingMetrics.padding(scale: 2) == 24)
    }

    @Test func closeButtonStaysInTopLeftCorner() {
        let frame = FloatingMetrics.closeFrame(scale: 1, windowHeight: 58)
        #expect(frame.minX == 8 && frame.maxY == 50)
        let big = FloatingMetrics.closeFrame(scale: 2, windowHeight: 116)
        #expect(big.minX == 16 && big.maxY == 100 + 0)
    }
}

struct FloatingResizeTests {
    private let start = CGRect(x: 100, y: 500, width: 140, height: 58)

    private func result(_ corner: FloatingCorner, dx: CGFloat, dy: CGFloat = 0, scale: Double = 1) -> (scale: Double, frame: CGRect) {
        FloatingResize.result(startFrame: start, startScale: scale, corner: corner, deltaX: dx, deltaY: dy)
    }

    @Test func bottomRightDragRightGrowsAndKeepsTopLeft() {
        let r = result(.bottomRight, dx: 70)
        #expect(r.scale == 1.5)
        #expect(r.frame.size == CGSize(width: 210, height: 87))
        #expect(r.frame.minX == 100 && r.frame.maxY == 558)
    }

    @Test func topLeftDragLeftGrowsAndKeepsBottomRight() {
        let r = result(.topLeft, dx: -70)
        #expect(r.scale == 1.5)
        #expect(r.frame.maxX == 240 && r.frame.minY == 500)
    }

    @Test func topRightKeepsBottomLeft() {
        let r = result(.topRight, dx: 70)
        #expect(r.frame.minX == 100 && r.frame.minY == 500)
    }

    @Test func bottomLeftKeepsTopRight() {
        let r = result(.bottomLeft, dx: -70)
        #expect(r.frame.maxX == 240 && r.frame.maxY == 558)
    }

    @Test func draggingTowardsCenterShrinks() {
        let r = result(.bottomRight, dx: -35)
        #expect(abs(r.scale - 0.75) < 0.001)
        #expect(r.frame.minX == 100 && r.frame.maxY == 558)
    }

    @Test func verticalDragAlsoScales() {
        // Przeciągnięcie prawego dolnego rogu w dół o 29 pt to to samo co 70 pt w poziomie (proporcje 140 x 58).
        let r = result(.bottomRight, dx: 0, dy: -29)
        #expect(abs(r.scale - 1.5) < 0.01)
    }

    @Test func diagonalDragUsesTheLongerMove() {
        let r = result(.bottomRight, dx: 70, dy: -10)
        #expect(abs(r.scale - 1.5) < 0.001)
    }

    @Test func scaleIsClampedAndAnchorStillHolds() {
        let big = result(.bottomRight, dx: 5000)
        #expect(big.scale == 3)
        #expect(big.frame.size.width == 420 && big.frame.minX == 100 && big.frame.maxY == 558)
        let small = result(.bottomRight, dx: -5000)
        #expect(small.scale == 0.6)
        #expect(small.frame.size.width == 84 && small.frame.maxY == 558)
    }

    @Test func dragStartsFromTheScaleAtGrab() {
        let r = FloatingResize.result(
            startFrame: CGRect(x: 0, y: 0, width: 280, height: 116), startScale: 2,
            corner: .bottomRight, deltaX: 140, deltaY: 0
        )
        #expect(r.scale == 3)
        let half = FloatingResize.result(
            startFrame: CGRect(x: 0, y: 0, width: 280, height: 116), startScale: 2,
            corner: .bottomRight, deltaX: -140, deltaY: 0
        )
        #expect(half.scale == 1)
    }
}

@MainActor
@Suite(.serialized)
struct FloatingScaleControllerTests {
    private func controller() async throws -> FloatingWindowController {
        try await Task.sleep(for: .seconds(2))
        return try #require(FloatingWindowController.shared)
    }

    @Test func settingScaleResizesWindowAndKeepsTopLeftCorner() async throws {
        let controller = try await controller()
        let defaults = UserDefaults.standard
        let saved = defaults.object(forKey: "floatingWindowScale")
        defer {
            if let saved { defaults.set(saved, forKey: "floatingWindowScale") } else { defaults.removeObject(forKey: "floatingWindowScale") }
        }
        let window = try #require(NSApp.windows.first { $0.level == .floating && $0 is NSPanel })

        controller.setScale(1)
        let topLeftBefore = NSPoint(x: window.frame.minX, y: window.frame.maxY)

        controller.setScale(2)
        #expect(controller.windowSize.width == 280)
        #expect(controller.windowSize.height == 116)
        #expect(window.frame.minX == topLeftBefore.x)
        #expect(window.frame.maxY == topLeftBefore.y)

        controller.setScale(0.6)
        #expect(controller.windowSize.width == 84)
        #expect(window.frame.maxY == topLeftBefore.y)

        controller.setScale(1)
    }

    @Test func scaleBeyondLimitsIsClamped() async throws {
        let controller = try await controller()
        let defaults = UserDefaults.standard
        let saved = defaults.object(forKey: "floatingWindowScale")
        defer {
            if let saved { defaults.set(saved, forKey: "floatingWindowScale") } else { defaults.removeObject(forKey: "floatingWindowScale") }
        }
        controller.setScale(50)
        #expect(controller.scale == 3)
        #expect(controller.windowSize.width == 420)
        controller.setScale(0)
        #expect(controller.scale == 0.6)
        controller.setScale(1)
    }

    @Test func pinchChangesScaleRelativeToCurrent() async throws {
        let controller = try await controller()
        let defaults = UserDefaults.standard
        let saved = defaults.object(forKey: "floatingWindowScale")
        defer {
            if let saved { defaults.set(saved, forKey: "floatingWindowScale") } else { defaults.removeObject(forKey: "floatingWindowScale") }
        }
        controller.setScale(1)
        controller.handleMagnify(0.5)
        #expect(abs(controller.scale - 1.5) < 0.001)
        controller.handleMagnify(-0.5)
        #expect(abs(controller.scale - 0.75) < 0.001)
        controller.handleMagnify(10)
        #expect(controller.scale == 3)
        controller.setScale(1)
    }

    @Test func cornerDragResizesWindowAndKeepsOppositeCorner() async throws {
        let controller = try await controller()
        let defaults = UserDefaults.standard
        let saved = defaults.object(forKey: "floatingWindowScale")
        defer {
            if let saved { defaults.set(saved, forKey: "floatingWindowScale") } else { defaults.removeObject(forKey: "floatingWindowScale") }
        }
        let window = try #require(NSApp.windows.first { $0.level == .floating && $0 is NSPanel })
        controller.setScale(1)
        let start = window.frame

        // Chwyt prawego dolnego rogu i przeciągnięcie o 70 pt w prawo: lewy górny róg stoi.
        controller.beginResize()
        controller.resizeDrag(corner: .bottomRight, delta: CGSize(width: 70, height: 0))
        #expect(controller.scale == 1.5)
        #expect(window.frame.width == 210)
        #expect(window.frame.minX == start.minX && window.frame.maxY == start.maxY)
        #expect(defaults.double(forKey: "floatingWindowScale") == 1.5)

        // Dalsze przeciąganie liczy się od chwili chwycenia, a nie od poprzedniego kroku.
        controller.resizeDrag(corner: .bottomRight, delta: CGSize(width: 35, height: 0))
        #expect(abs(controller.scale - 1.25) < 0.001)

        // Chwyt lewego górnego rogu: prawy dolny róg stoi.
        controller.setScale(1)
        let before = window.frame
        controller.beginResize()
        controller.resizeDrag(corner: .topLeft, delta: CGSize(width: -70, height: 0))
        #expect(window.frame.maxX == before.maxX && window.frame.minY == before.minY)

        controller.setScale(1)
    }

    @Test func eachCornerHasANonDraggingHandleBelowTheCloseButton() async throws {
        let controller = try await controller()
        #expect(Set(controller.handleCorners) == Set(FloatingCorner.allCases))
        let window = try #require(NSApp.windows.first { $0.level == .floating && $0 is NSPanel })
        let container = try #require(window.contentView)
        let handles = container.subviews.compactMap { $0 as? ResizeHandleView }
        #expect(handles.count == 4)
        #expect(handles.allSatisfy { !$0.mouseDownCanMoveWindow })
        let closeIndex = try #require(container.subviews.firstIndex { $0 is NSButton })
        let lastHandleIndex = try #require(container.subviews.lastIndex { $0 is ResizeHandleView })
        #expect(closeIndex > lastHandleIndex)
    }

    @Test func clicksReachTheRightViewInCornersOverCloseButtonAndCenter() async throws {
        _ = try await controller()
        let window = try #require(NSApp.windows.first { $0.level == .floating && $0 is NSPanel })
        let container = try #require(window.contentView)
        let size = window.frame.size

        let bottomRight = container.hitTest(NSPoint(x: size.width - 4, y: 4))
        #expect((bottomRight as? ResizeHandleView)?.corner == .bottomRight)

        let topLeftEdge = container.hitTest(NSPoint(x: 3, y: size.height - 3))
        #expect((topLeftEdge as? ResizeHandleView)?.corner == .topLeft)

        let closeCenter = container.hitTest(NSPoint(x: 15, y: size.height - 15))
        #expect(closeCenter is NSButton)

        let topRight = container.hitTest(NSPoint(x: size.width - 10, y: size.height - 10))
        #expect((topRight as? ResizeHandleView)?.corner == .topRight)

        let center = container.hitTest(NSPoint(x: size.width / 2, y: size.height / 2))
        #expect(center != nil && !(center is ResizeHandleView) && !(center is NSButton))
        #expect(center?.mouseDownCanMoveWindow == true)
    }

    @Test func handlesStayInCornersAfterResizing() async throws {
        let controller = try await controller()
        let defaults = UserDefaults.standard
        let saved = defaults.object(forKey: "floatingWindowScale")
        defer {
            if let saved { defaults.set(saved, forKey: "floatingWindowScale") } else { defaults.removeObject(forKey: "floatingWindowScale") }
        }
        let window = try #require(NSApp.windows.first { $0.level == .floating && $0 is NSPanel })
        let container = try #require(window.contentView)
        controller.setScale(2)
        let handles = container.subviews.compactMap { $0 as? ResizeHandleView }
        let size = window.frame.size
        for handle in handles {
            let expectedX = handle.corner.isLeft ? 0 : size.width - ResizeHandleView.size
            let expectedY = handle.corner.isTop ? size.height - ResizeHandleView.size : 0
            #expect(handle.frame.origin == NSPoint(x: expectedX, y: expectedY))
        }
        controller.setScale(1)
    }

    @Test func slidersChangeInSettingsResizesWindow() async throws {
        let controller = try await controller()
        let defaults = UserDefaults.standard
        let saved = defaults.object(forKey: "floatingWindowScale")
        defer {
            if let saved { defaults.set(saved, forKey: "floatingWindowScale") } else { defaults.removeObject(forKey: "floatingWindowScale") }
        }
        controller.setScale(1)
        // Tak zmienia się wartość, gdy ktoś przesuwa suwak w ustawieniach (zapis bezpośrednio do UserDefaults).
        defaults.set(1.5, forKey: "floatingWindowScale")
        try await Task.sleep(for: .seconds(0.5))
        #expect(controller.windowSize.width == 210)
        controller.setScale(1)
    }
}
