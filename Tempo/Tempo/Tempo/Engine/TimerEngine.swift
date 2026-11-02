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
    private(set) var duration: TimeInterval = 0
    private(set) var endDate: Date?
    private(set) var remainingWhenPaused: TimeInterval?
    private(set) var startDate: Date?
    private(set) var elapsedWhenPaused: TimeInterval = 0

    @ObservationIgnored var onEvent: ((TimerEvent) -> Void)?
    @ObservationIgnored private var selectedTimerDuration: TimeInterval = 0
    @ObservationIgnored private let now: () -> Date

    init(now: @escaping () -> Date = Date.init) {
        self.now = now
    }

    func setMode(_ newMode: TimerMode) {
        guard state == .idle || state == .finished else { return }
        mode = newMode
        clearRun()
        duration = newMode == .timer ? selectedTimerDuration : 0
    }

    func select(minutes: Double) {
        guard mode == .timer, state == .idle || state == .finished else { return }
        selectedTimerDuration = max(minutes, 0) * 60
        clearRun()
        duration = selectedTimerDuration
    }

    func start(minutes: Double) {
        guard mode == .timer else { return }
        selectedTimerDuration = minutes * 60
        beginCountdown(duration: selectedTimerDuration)
    }

    func startStopwatch() {
        guard mode == .stopwatch, state == .idle || state == .finished else { return }
        beginStopwatch()
    }

    func pause() {
        guard state == .running else { return }
        switch mode {
        case .timer:
            remainingWhenPaused = remaining()
            endDate = nil
        case .stopwatch:
            elapsedWhenPaused = elapsed()
            startDate = nil
        }
        state = .paused
    }

    func resume() {
        guard state == .paused else { return }
        switch mode {
        case .timer:
            guard let left = remainingWhenPaused else { return }
            endDate = now().addingTimeInterval(left)
            remainingWhenPaused = nil
        case .stopwatch:
            startDate = now().addingTimeInterval(-elapsedWhenPaused)
        }
        state = .running
    }

    func cancel() {
        clearRun()
        duration = mode == .timer ? selectedTimerDuration : 0
    }

    func restart() {
        guard state != .idle else { return }
        switch mode {
        case .timer: beginCountdown(duration: duration)
        case .stopwatch: beginStopwatch()
        }
    }

    /// Jeden przycisk start / pauza / wznów: z bezczynności i po końcu timera startuje (timer z ostatnim czasem
    /// albo stoper), gdy biegnie, wstrzymuje, gdy jest wstrzymany, wznawia.
    func togglePlayPause() {
        switch state {
        case .running:
            pause()
        case .paused:
            resume()
        case .idle, .finished:
            switch mode {
            case .timer:
                guard duration > 0 else { return }
                start(minutes: duration / 60)
            case .stopwatch:
                startStopwatch()
            }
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

    func elapsed(at date: Date? = nil) -> TimeInterval {
        switch state {
        case .idle:
            return 0
        case .paused, .finished:
            return elapsedWhenPaused
        case .running:
            guard let startDate else { return 0 }
            return max((date ?? now()).timeIntervalSince(startDate), 0)
        }
    }

    /// Czas do pokazania: pozostały w timerze, upływający w stoperze.
    func displayedTime(at date: Date? = nil) -> TimeInterval {
        mode == .timer ? remaining(at: date) : elapsed(at: date)
    }

    func refresh() {
        guard mode == .timer, state == .running, let end = endDate, end <= now() else { return }
        state = .finished
        onEvent?(.timerFinished)
    }

    private func clearRun() {
        endDate = nil
        remainingWhenPaused = nil
        startDate = nil
        elapsedWhenPaused = 0
        state = .idle
    }

    private func beginCountdown(duration: TimeInterval) {
        self.duration = duration
        endDate = now().addingTimeInterval(duration)
        remainingWhenPaused = nil
        state = .running
    }

    private func beginStopwatch() {
        startDate = now()
        elapsedWhenPaused = 0
        state = .running
    }
}
