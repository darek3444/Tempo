//
//  PomodoroTests.swift
//  TempoTests
//

import Foundation
import Testing
@testable import Tempo

struct PomodoroTests {
    let clock = FakeClock()
    let engine: TimerEngine
    var events: EventLog

    final class EventLog {
        var items: [TimerEvent] = []
    }

    init() {
        let clock = self.clock
        let log = EventLog()
        let engine = TimerEngine(now: { clock.current })
        var config = PomodoroConfig()
        config.focus = 10
        config.shortBreak = 10
        config.longBreak = 10
        engine.configure(config)
        engine.onEvent = { log.items.append($0) }
        engine.setMode(.pomodoro)
        self.engine = engine
        self.events = log
    }

    private func tenSeconds() {
        clock.advance(10)
        engine.refresh()
    }

    @Test func idleShowsFocusDuration() {
        #expect(engine.mode == .pomodoro)
        #expect(engine.state == .idle)
        #expect(engine.remaining() == 10)
    }

    @Test func fullCycleRunsFromFirstFocusToLongBreakAndFinishes() {
        engine.startPomodoro()
        #expect(engine.phase == .focus && engine.cycle == 1)

        let expected: [(PomodoroPhase, Int)] = [
            (.shortBreak, 1), (.focus, 2), (.shortBreak, 2), (.focus, 3),
            (.shortBreak, 3), (.focus, 4), (.longBreak, 4),
        ]
        for (phase, cycle) in expected {
            tenSeconds()
            #expect(engine.state == .running)
            #expect(engine.phase == phase)
            #expect(engine.cycle == cycle)
        }
        tenSeconds()
        #expect(engine.state == .finished)
    }

    @Test func eventsFollowThePhases() {
        engine.startPomodoro()
        tenSeconds()
        tenSeconds()
        #expect(events.items == [.focusEnded, .breakEnded])
    }

    @Test func longSleepSkipsPhasesAndReportsLastEventOnly() {
        engine.startPomodoro()
        clock.advance(25)
        engine.refresh()
        #expect(engine.phase == .focus)
        #expect(engine.cycle == 2)
        #expect(events.items == [.breakEnded])
        #expect(engine.remaining() == 5)
    }

    @Test func veryLongSleepEndsTheSession() {
        engine.startPomodoro()
        clock.advance(100_000)
        engine.refresh()
        #expect(engine.state == .finished)
        #expect(events.items.last == .breakEnded)
    }

    @Test func labelShowsPhaseAndCycle() {
        engine.startPomodoro()
        #expect(engine.phase.label(cycle: engine.cycle, cycles: engine.pomodoro.cycles) == "focus 1/4")
        tenSeconds()
        #expect(engine.phase.label(cycle: engine.cycle, cycles: engine.pomodoro.cycles) == "break 1/4")
    }

    @Test func cancelResetsToFirstFocus() {
        engine.startPomodoro()
        tenSeconds()
        tenSeconds()
        engine.cancel()
        #expect(engine.state == .idle)
        #expect(engine.phase == .focus)
        #expect(engine.cycle == 1)
        #expect(engine.remaining() == 10)
    }

    @Test func restartRestartsCurrentPhase() {
        engine.startPomodoro()
        tenSeconds()
        clock.advance(4)
        engine.restart()
        #expect(engine.phase == .shortBreak)
        #expect(engine.remaining() == 10)
    }

    @Test func restartAfterFinishedStartsNewSession() {
        engine.startPomodoro()
        clock.advance(100_000)
        engine.refresh()
        engine.restart()
        #expect(engine.state == .running)
        #expect(engine.phase == .focus)
        #expect(engine.cycle == 1)
    }

    @Test func pauseAndResumeKeepThePhase() {
        engine.startPomodoro()
        clock.advance(4)
        engine.pause()
        clock.advance(100)
        engine.resume()
        #expect(engine.remaining() == 6)
        clock.advance(6)
        engine.refresh()
        #expect(engine.phase == .shortBreak)
    }

    @Test func switchingModeKeepsTimerSelection() {
        engine.setMode(.timer)
        engine.select(minutes: 12)
        engine.setMode(.pomodoro)
        #expect(engine.remaining() == 10)
        engine.setMode(.timer)
        #expect(engine.remaining() == 720)
    }

    @Test func modeCannotChangeWhileRunning() {
        engine.startPomodoro()
        engine.setMode(.timer)
        #expect(engine.mode == .pomodoro)
    }

    @Test func timerStartIsIgnoredInPomodoroMode() {
        engine.start(minutes: 5)
        #expect(engine.state == .idle)
    }

    @Test func timerModeFinishReportsEvent() {
        engine.setMode(.timer)
        engine.start(minutes: 1)
        clock.advance(61)
        engine.refresh()
        #expect(events.items == [.timerFinished])
    }

    @Test func notificationTitlesMatchDesign() {
        #expect(TimerEvent.focusEnded.notificationTitle == "time for a break")
        #expect(TimerEvent.breakEnded.notificationTitle == "back to work")
        #expect(TimerEvent.timerFinished.notificationTitle == "time's up")
    }

    @Test func configFromMinutesClampsToAtLeastOne() {
        let config = PomodoroConfig(focusMinutes: 0, shortBreakMinutes: 5, longBreakMinutes: 15, cycles: 0)
        #expect(config.focus == 60)
        #expect(config.cycles == 1)
    }
}
