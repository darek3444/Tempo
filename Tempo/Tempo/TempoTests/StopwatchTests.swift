//
//  StopwatchTests.swift
//  TempoTests
//

import Foundation
import Testing
@testable import Tempo

struct StopwatchTests {
    let clock = FakeClock()
    let engine: TimerEngine

    init() {
        let clock = self.clock
        engine = TimerEngine(now: { clock.current })
        engine.setMode(.stopwatch)
    }

    @Test func idleShowsZero() {
        #expect(engine.mode == .stopwatch)
        #expect(engine.state == .idle)
        #expect(engine.displayedTime() == 0)
    }

    @Test func countsUpWhileRunning() {
        engine.startStopwatch()
        clock.advance(75)
        #expect(engine.state == .running)
        #expect(engine.displayedTime() == 75)
    }

    @Test func neverFinishes() {
        engine.startStopwatch()
        clock.advance(100_000)
        engine.refresh()
        #expect(engine.state == .running)
        #expect(engine.displayedTime() == 100_000)
    }

    @Test func pauseFreezesAndResumeContinues() {
        engine.startStopwatch()
        clock.advance(30)
        engine.pause()
        clock.advance(500)
        #expect(engine.state == .paused)
        #expect(engine.displayedTime() == 30)
        engine.resume()
        clock.advance(10)
        #expect(engine.displayedTime() == 40)
    }

    @Test func cancelResetsToZero() {
        engine.startStopwatch()
        clock.advance(30)
        engine.cancel()
        #expect(engine.state == .idle)
        #expect(engine.displayedTime() == 0)
    }

    @Test func restartStartsFromZeroAndKeepsRunning() {
        engine.startStopwatch()
        clock.advance(30)
        engine.restart()
        #expect(engine.state == .running)
        #expect(engine.displayedTime() == 0)
        clock.advance(5)
        #expect(engine.displayedTime() == 5)
    }

    @Test func restartFromPausedRuns() {
        engine.startStopwatch()
        clock.advance(30)
        engine.pause()
        engine.restart()
        #expect(engine.state == .running)
        #expect(engine.displayedTime() == 0)
    }

    @Test func timerStartIsIgnoredInStopwatchMode() {
        engine.start(minutes: 5)
        #expect(engine.state == .idle)
    }

    @Test func modeCannotChangeWhileRunning() {
        engine.startStopwatch()
        engine.setMode(.timer)
        #expect(engine.mode == .stopwatch)
    }

    @Test func switchingModeKeepsTimerSelection() {
        engine.setMode(.timer)
        engine.select(minutes: 12)
        engine.setMode(.stopwatch)
        #expect(engine.displayedTime() == 0)
        engine.setMode(.timer)
        #expect(engine.displayedTime() == 720)
    }

    @Test func displayUsesFloorForStopwatchAndCeilForTimer() {
        engine.startStopwatch()
        clock.advance(59.9)
        #expect(engine.display() == "0:59")
        #expect(engine.display(compact: true) == "0m")

        engine.setMode(.stopwatch)
        engine.cancel()
        engine.setMode(.timer)
        engine.start(minutes: 1)
        clock.advance(0.5)
        #expect(engine.display() == "1:00")
        #expect(engine.display(compact: true) == "1m")
    }

    @Test func timerEventTitle() {
        #expect(TimerEvent.timerFinished.notificationTitle == "Time's Up")
    }
}
