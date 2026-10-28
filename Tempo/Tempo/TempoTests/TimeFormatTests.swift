//
//  TimeFormatTests.swift
//  TempoTests
//

import Testing
@testable import Tempo

struct TimeFormatTests {
    @Test func expandedUnderOneHour() {
        #expect(TimeFormat.expanded(0) == "0:00")
        #expect(TimeFormat.expanded(59) == "0:59")
        #expect(TimeFormat.expanded(60) == "1:00")
        #expect(TimeFormat.expanded(24 * 60 + 59) == "24:59")
        #expect(TimeFormat.expanded(3599) == "59:59")
    }

    @Test func expandedFromOneHour() {
        #expect(TimeFormat.expanded(3600) == "1:00:00")
        #expect(TimeFormat.expanded(3600 + 5 * 60) == "1:05:00")
    }

    @Test func expandedRoundsUpFractions() {
        #expect(TimeFormat.expanded(299.6) == "5:00")
        #expect(TimeFormat.expanded(0.3) == "0:01")
    }

    @Test func countingUpRoundsDown() {
        #expect(TimeFormat.expanded(59.9, countingUp: true) == "0:59")
        #expect(TimeFormat.expanded(60, countingUp: true) == "1:00")
        #expect(TimeFormat.compact(119, countingUp: true) == "1m")
        #expect(TimeFormat.compact(3 * 3600 + 42 * 60 + 59, countingUp: true) == "3h 42m")
    }

    @Test func negativeValuesShowZero() {
        #expect(TimeFormat.expanded(-5) == "0:00")
        #expect(TimeFormat.compact(-5) == "0m")
    }

    @Test func compactUnderOneHour() {
        #expect(TimeFormat.compact(0) == "0m")
        #expect(TimeFormat.compact(1) == "1m")
        #expect(TimeFormat.compact(60) == "1m")
        #expect(TimeFormat.compact(61) == "2m")
        #expect(TimeFormat.compact(24 * 60) == "24m")
    }

    @Test func compactFromOneHour() {
        #expect(TimeFormat.compact(3600) == "1h 0m")
        #expect(TimeFormat.compact(3 * 3600 + 42 * 60) == "3h 42m")
    }
}
