//
//  FloatingMetrics.swift
//  Tempo
//

import CoreGraphics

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

    /// Krzyżyk w lewym górnym rogu (współrzędne AppKit: początek w lewym dolnym rogu okna).
    static func closeFrame(scale: Double, windowHeight: CGFloat) -> CGRect {
        let s = clamp(scale)
        return CGRect(x: 8 * s, y: windowHeight - 22 * s, width: 14 * s, height: 14 * s)
    }
}
