//
//  TimerEngine.swift
//  Tempo
//

import Foundation
import Observation

@Observable
final class TimerEngine {
    private(set) var state: TimerState = .idle
    private(set) var mode: TimerMode = .timer
    private(set) var phase: PomodoroPhase = .focus
    private(set) var cycle = 1
    private(set) var pomodoro = PomodoroConfig()
    private(set) var duration: TimeInterval = 0
    private(set) var endDate: Date?
    private(set) var remainingWhenPaused: TimeInterval?

    @ObservationIgnored var onEvent: ((TimerEvent) -> Void)?
    @ObservationIgnored private var selectedTimerDuration: TimeInterval = 0
    @ObservationIgnored private let now: () -> Date

    init(now: @escaping () -> Date = Date.init) {
        self.now = now
    }

    func setMode(_ newMode: TimerMode) {
        guard state == .idle || state == .finished else { return }
        mode = newMode
        phase = .focus
        cycle = 1
        endDate = nil
        remainingWhenPaused = nil
        state = .idle
        duration = newMode == .pomodoro ? pomodoro.focus : selectedTimerDuration
    }

    func configure(_ config: PomodoroConfig) {
        pomodoro = config
        if mode == .pomodoro && state == .idle {
            duration = config.focus
        }
    }

    func select(minutes: Double) {
        guard mode == .timer, state == .idle || state == .finished else { return }
        selectedTimerDuration = max(minutes, 0) * 60
        duration = selectedTimerDuration
        endDate = nil
        remainingWhenPaused = nil
        state = .idle
    }

    func start(minutes: Double) {
        guard mode == .timer else { return }
        selectedTimerDuration = minutes * 60
        begin(duration: selectedTimerDuration)
    }

    func startPomodoro() {
        guard mode == .pomodoro, state == .idle || state == .finished else { return }
        phase = .focus
        cycle = 1
        begin(duration: pomodoro.focus)
    }

    func pause() {
        guard state == .running else { return }
        remainingWhenPaused = remaining()
        endDate = nil
        state = .paused
    }

    func resume() {
        guard state == .paused, let left = remainingWhenPaused else { return }
        endDate = now().addingTimeInterval(left)
        remainingWhenPaused = nil
        state = .running
    }

    func cancel() {
        endDate = nil
        remainingWhenPaused = nil
        state = .idle
        if mode == .pomodoro {
            phase = .focus
            cycle = 1
            duration = pomodoro.focus
        } else {
            duration = selectedTimerDuration
        }
    }

    func restart() {
        guard state != .idle else { return }
        if mode == .pomodoro && state == .finished {
            startPomodoro()
        } else {
            begin(duration: duration)
        }
    }

    func remaining(at date: Date? = nil) -> TimeInterval {
        switch state {
        case .idle:
            return duration
        case .paused:
            return remainingWhenPaused ?? 0
        case .finished:
            return 0
        case .running:
            guard let endDate else { return 0 }
            let left = endDate.timeIntervalSince(date ?? now())
            return min(max(left, 0), duration)
        }
    }

    func refresh() {
        guard state == .running, let end = endDate else { return }
        let current = now()
        guard end <= current else { return }
        switch mode {
        case .timer:
            state = .finished
            onEvent?(.timerFinished)
        case .pomodoro:
            advancePomodoro(from: end, until: current)
        }
    }

    private func begin(duration: TimeInterval) {
        self.duration = duration
        endDate = now().addingTimeInterval(duration)
        remainingWhenPaused = nil
        state = .running
    }

    /// Przechodzi przez kolejne fazy, także te, które minęły podczas uśpienia.
    /// Zdarzenie zgłaszane jest tylko dla ostatniego przejścia.
    private func advancePomodoro(from start: Date, until current: Date) {
        var boundary = start
        var event: TimerEvent?
        var steps = 0
        while boundary <= current && steps < 32 {
            steps += 1
            switch phase {
            case .focus:
                event = .focusEnded
                phase = cycle >= pomodoro.cycles ? .longBreak : .shortBreak
            case .shortBreak:
                event = .breakEnded
                cycle += 1
                phase = .focus
            case .longBreak:
                endDate = boundary
                state = .finished
                onEvent?(.breakEnded)
                return
            }
            duration = pomodoro.duration(for: phase)
            boundary = boundary.addingTimeInterval(duration)
            endDate = boundary
        }
        if let event { onEvent?(event) }
    }
}
