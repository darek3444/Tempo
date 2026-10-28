//
//  TimerEngineTests.swift
//  TempoTests
//

import Foundation
import Testing
@testable import Tempo

final class FakeClock {
    var current = Date(timeIntervalSince1970: 1_000_000)
    func advance(_ seconds: TimeInterval) { current.addTimeInterval(seconds) }
}

struct TimerEngineTests {
    let clock = FakeClock()
    let engine: TimerEngine

    init() {
        let clock = self.clock
        engine = TimerEngine(now: { clock.current })
    }

    @Test func startSetsRunningAndFullRemaining() {
        engine.start(minutes: 5)
        #expect(engine.state == .running)
        #expect(engine.remaining() == 300)
    }

    @Test func remainingDropsWithTime() {
        engine.start(minutes: 5)
        clock.advance(100)
        #expect(engine.remaining() == 200)
    }

    @Test func pauseFreezesRemainingTime() {
        engine.start(minutes: 5)
        clock.advance(60)
        engine.pause()
        clock.advance(600)
        #expect(engine.state == .paused)
        #expect(engine.remaining() == 240)
    }

    @Test func resumeContinuesFromPausedRemaining() {
        engine.start(minutes: 5)
        clock.advance(60)
        engine.pause()
        clock.advance(600)
        engine.resume()
        #expect(engine.state == .running)
        #expect(engine.remaining() == 240)
        clock.advance(40)
        #expect(engine.remaining() == 200)
    }

    @Test func clockJumpForwardFinishesTimer() {
        engine.start(minutes: 5)
        clock.advance(3600)
        #expect(engine.remaining() == 0)
        engine.refresh()
        #expect(engine.state == .finished)
    }

    @Test func clockJumpBackwardDoesNotExceedDuration() {
        engine.start(minutes: 5)
        clock.advance(-3600)
        #expect(engine.remaining() == 300)
    }

    @Test func refreshKeepsRunningBeforeEnd() {
        engine.start(minutes: 5)
        clock.advance(299)
        engine.refresh()
        #expect(engine.state == .running)
    }

    @Test func cancelReturnsToIdle() {
        engine.start(minutes: 5)
        clock.advance(60)
        engine.cancel()
        #expect(engine.state == .idle)
        #expect(engine.endDate == nil)
        #expect(engine.remainingWhenPaused == nil)
    }

    @Test func restartStartsAgainWithSameDuration() {
        engine.start(minutes: 5)
        clock.advance(120)
        engine.restart()
        #expect(engine.state == .running)
        #expect(engine.remaining() == 300)
    }

    @Test func restartAfterFinishedWorks() {
        engine.start(minutes: 1)
        clock.advance(100)
        engine.refresh()
        engine.restart()
        #expect(engine.state == .running)
        #expect(engine.remaining() == 60)
    }

    @Test func selectSetsDurationWhileIdle() {
        engine.select(minutes: 25)
        #expect(engine.state == .idle)
        #expect(engine.remaining() == 1500)
    }

    @Test func selectIsIgnoredWhileRunning() {
        engine.start(minutes: 5)
        engine.select(minutes: 25)
        #expect(engine.state == .running)
        #expect(engine.remaining() == 300)
    }

    @Test func selectAfterFinishedGoesBackToIdle() {
        engine.start(minutes: 1)
        clock.advance(100)
        engine.refresh()
        engine.select(minutes: 10)
        #expect(engine.state == .idle)
        #expect(engine.remaining() == 600)
    }

    @Test func invalidActionsAreIgnored() {
        engine.pause()
        engine.resume()
        engine.restart()
        #expect(engine.state == .idle)

        engine.start(minutes: 5)
        engine.resume()
        #expect(engine.state == .running)

        engine.pause()
        engine.pause()
        #expect(engine.state == .paused)
    }
}
