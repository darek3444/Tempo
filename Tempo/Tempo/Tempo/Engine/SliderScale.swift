//
//  SliderScale.swift
//  Tempo
//

import Foundation

struct SliderScale {
    var maxMinutes = 120

    func fraction(forSeconds seconds: TimeInterval) -> Double {
        min(max(seconds / 60 / Double(maxMinutes), 0), 1)
    }

    func minutes(forFraction fraction: Double) -> Int {
        Int((min(max(fraction, 0), 1) * Double(maxMinutes)).rounded())
    }
}
