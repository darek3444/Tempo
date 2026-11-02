//
//  FloatingMetrics.swift
//  Tempo
//

import CoreGraphics

enum FloatingCorner: CaseIterable {
    case topLeft, topRight, bottomLeft, bottomRight

    var isLeft: Bool { self == .topLeft || self == .bottomLeft }
    var isTop: Bool { self == .topLeft || self == .topRight }
}

/// Rozciąganie okienka za róg: z długości przeciągnięcia liczy nową skalę i położenie.
/// Okienko zachowuje proporcje, a róg przeciwległy do chwyconego zostaje na miejscu.
/// Współrzędne jak w AppKit: początek w lewym dolnym rogu, oś Y rośnie w górę.
enum FloatingResize {
    static func result(
        startFrame: CGRect,
        startScale: Double,
        corner: FloatingCorner,
        deltaX: CGFloat,
        deltaY: CGFloat
    ) -> (scale: Double, frame: CGRect) {
        let aspect = FloatingMetrics.baseSize.width / FloatingMetrics.baseSize.height
        let widthChange = corner.isLeft ? -deltaX : deltaX
        let heightChange = (corner.isTop ? deltaY : -deltaY) * aspect
        // Liczy się dłuższy ruch, więc działa i przeciąganie po przekątnej, i w poziomie, i w pionie.
        let effective = abs(widthChange) >= abs(heightChange) ? widthChange : heightChange
        let newWidth = max(startFrame.width + effective, 1)
        let scale = FloatingMetrics.clamp(startScale * Double(newWidth / startFrame.width))
        let size = FloatingMetrics.size(scale: scale)
        let x = corner.isLeft ? startFrame.maxX - size.width : startFrame.minX
        let y = corner.isTop ? startFrame.minY : startFrame.maxY - size.height
        return (scale, CGRect(origin: CGPoint(x: x, y: y), size: size))
    }
}

/// Wymiary pływającego okienka policzone z jednego współczynnika skali (1,0 to rozmiar bazowy).
enum FloatingMetrics {
    static let minScale = 0.6
    static let maxScale = 3.0

    static let baseSize = CGSize(width: 140, height: 58)
    static let baseCornerRadius: CGFloat = 18
    static let baseCounterFont: CGFloat = 33
    static let baseTitleFont: CGFloat = 10
    static let basePadding: CGFloat = 12

    static func clamp(_ scale: Double) -> Double {
        min(max(scale, minScale), maxScale)
    }

    static func size(scale: Double) -> CGSize {
        let s = clamp(scale)
        return CGSize(width: (baseSize.width * s).rounded(), height: (baseSize.height * s).rounded())
    }

    static func cornerRadius(scale: Double) -> CGFloat { baseCornerRadius * clamp(scale) }
    static func counterFont(scale: Double) -> CGFloat { baseCounterFont * clamp(scale) }
    static func titleFont(scale: Double) -> CGFloat { baseTitleFont * clamp(scale) }
    static func padding(scale: Double) -> CGFloat { basePadding * clamp(scale) }

    /// Przycisk pełnego ekranu w prawym górnym rogu (współrzędne AppKit jak wyżej). Leży na lewo od uchwytu
    /// zmiany rozmiaru (16 pt), żeby nie zasłaniał rogu, za który się rozciąga okienko.
    static func fullscreenButtonFrame(scale: Double, windowSize: CGSize, handleSize: CGFloat = 16) -> CGRect {
        let s = clamp(scale)
        return CGRect(x: windowSize.width - 22 * s - handleSize, y: windowSize.height - 22 * s, width: 14 * s, height: 14 * s)
    }

    /// Krzyżyk w lewym górnym rogu (współrzędne AppKit: początek w lewym dolnym rogu okna).
    static func closeFrame(scale: Double, windowHeight: CGFloat) -> CGRect {
        let s = clamp(scale)
        return CGRect(x: 8 * s, y: windowHeight - 22 * s, width: 14 * s, height: 14 * s)
    }
}
