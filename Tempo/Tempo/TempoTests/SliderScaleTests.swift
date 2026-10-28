//
//  SliderScaleTests.swift
//  TempoTests
//

import Testing
@testable import Tempo

struct SliderScaleTests {
    let scale = SliderScale()

    @Test func fractionFromSeconds() {
        #expect(scale.fraction(forSeconds: 0) == 0)
        #expect(scale.fraction(forSeconds: 60 * 60) == 0.5)
        #expect(scale.fraction(forSeconds: 120 * 60) == 1)
    }

    @Test func fractionIsClamped() {
        #expect(scale.fraction(forSeconds: 500 * 60) == 1)
        #expect(scale.fraction(forSeconds: -10) == 0)
    }

    @Test func minutesFromFractionRoundsToWholeMinutes() {
        #expect(scale.minutes(forFraction: 0) == 0)
        #expect(scale.minutes(forFraction: 0.5) == 60)
        #expect(scale.minutes(forFraction: 1) == 120)
        #expect(scale.minutes(forFraction: 0.2087) == 25)
    }

    @Test func minutesFromFractionIsClamped() {
        #expect(scale.minutes(forFraction: -1) == 0)
        #expect(scale.minutes(forFraction: 3) == 120)
    }
}
