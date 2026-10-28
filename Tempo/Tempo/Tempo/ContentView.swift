//
//  ContentView.swift
//  Tempo
//
//  Created by Darek Strzepek on 28/10/2026.
//

import SwiftUI

struct ContentView: View {
    let engine: TimerEngine

    @AppStorage("preset1Minutes") private var preset1 = 5
    @AppStorage("preset2Minutes") private var preset2 = 10
    @AppStorage("preset3Minutes") private var preset3 = 25
    @AppStorage("focusMinutes") private var focusMinutes = 25
    @AppStorage("shortBreakMinutes") private var shortBreakMinutes = 5
    @AppStorage("longBreakMinutes") private var longBreakMinutes = 15
    @AppStorage("cyclesBeforeLongBreak") private var cycles = 4
    @AppStorage("taskTitle") private var taskTitle = ""
    @AppStorage("showFloatingWindow") private var showFloatingWindow = true

    @State private var isEditingMinutes = false
    @State private var typedMinutes = ""
    @FocusState private var minutesFieldFocused: Bool

    private let scale = SliderScale()

    private var pomodoroConfig: PomodoroConfig {
        PomodoroConfig(
            focusMinutes: focusMinutes,
            shortBreakMinutes: shortBreakMinutes,
            longBreakMinutes: longBreakMinutes,
            cycles: cycles
        )
    }

    private var isRunning: Bool {
        engine.state == .running || engine.state == .paused
    }

    private var isBreak: Bool {
        engine.mode == .pomodoro && engine.phase != .focus && engine.state != .idle
    }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            panel(remaining: engine.remaining(at: context.date))
        }
        .padding(16)
        .frame(width: 320)
        .background(Theme.panel.opacity(0.85))
        .preferredColorScheme(.dark)
        .simultaneousGesture(TapGesture().onEnded { AlarmPlayer.shared.stop() })
        .onAppear { engine.configure(pomodoroConfig) }
        .onChange(of: pomodoroConfig) { _, config in engine.configure(config) }
    }

    private func panel(remaining: TimeInterval) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            TextField(
                "",
                text: $taskTitle,
                prompt: Text("what are you working on?").foregroundStyle(Theme.textSecondary)
            )
            .textFieldStyle(.plain)
            .font(.system(size: 13, weight: .regular))
            .foregroundStyle(.white)
            .lineLimit(1)

            NotchedSlider(
                fraction: scale.fraction(forSeconds: remaining),
                markerColor: markerColor,
                isInteractive: engine.mode == .timer && !isRunning,
                tickCount: scale.maxMinutes,
                onChange: { engine.select(minutes: Double(scale.minutes(forFraction: $0))) }
            )

            HStack(spacing: 16) {
                topRow
                Spacer()
                optionsMenu
            }

            HStack(alignment: .lastTextBaseline) {
                mainButton
                Spacer()
                VStack(alignment: .trailing, spacing: 0) {
                    if engine.mode == .pomodoro {
                        Text(engine.phase.label(cycle: engine.cycle, cycles: engine.pomodoro.cycles))
                            .font(.system(size: 12, weight: .regular))
                            .foregroundStyle(isBreak ? Theme.success : Theme.textSecondary)
                    }
                    counter(remaining: remaining)
                }
            }
            .frame(minHeight: 84, alignment: .bottom)
        }
    }

    private var markerColor: Color {
        guard isRunning else { return .white }
        return isBreak ? Theme.success : Theme.accent
    }

    @ViewBuilder
    private var topRow: some View {
        if isRunning {
            textButton("cancel") { engine.cancel() }
            textButton("restart") { engine.restart() }
        } else if engine.mode == .pomodoro {
            let c = engine.pomodoro
            Text("focus \(Int(c.focus / 60))m · break \(Int(c.shortBreak / 60))m · long break \(Int(c.longBreak / 60))m")
                .font(.system(size: 12, weight: .regular))
                .foregroundStyle(Theme.textSecondary)
        } else {
            textButton("\(preset1)m") { engine.start(minutes: Double(preset1)) }
            textButton("\(preset2)m") { engine.start(minutes: Double(preset2)) }
            textButton("\(preset3)m") { engine.start(minutes: Double(preset3)) }
        }
    }

    private var optionsMenu: some View {
        Menu {
            Picker("", selection: Binding(get: { engine.mode }, set: { engine.setMode($0) })) {
                Text("timer").tag(TimerMode.timer)
                Text("pomodoro").tag(TimerMode.pomodoro)
            }
            .pickerStyle(.inline)
            Divider()
            Toggle("show floating window", isOn: $showFloatingWindow)
            Button("settings...") { AppActions.openSettings() }
            Divider()
            Button("quit") { AppActions.quit() }
        } label: {
            Text("...")
                .font(.system(size: 17, weight: .regular))
                .foregroundStyle(Theme.textSecondary)
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .fixedSize()
    }

    @ViewBuilder
    private var mainButton: some View {
        switch engine.state {
        case .idle:
            textButton("start") {
                if engine.mode == .pomodoro {
                    engine.startPomodoro()
                } else {
                    engine.start(minutes: engine.duration / 60)
                }
            }
            .disabled(engine.duration <= 0)
        case .running:
            textButton("pause") { engine.pause() }
        case .paused:
            textButton("resume") { engine.resume() }
        case .finished:
            textButton("restart") { engine.restart() }
        }
    }

    @ViewBuilder
    private func counter(remaining: TimeInterval) -> some View {
        let font = Font.system(size: 56, weight: .light).monospacedDigit()
        if isEditingMinutes {
            TextField("", text: $typedMinutes)
                .textFieldStyle(.plain)
                .font(font)
                .multilineTextAlignment(.trailing)
                .focused($minutesFieldFocused)
                .frame(width: 180)
                .onSubmit(applyTypedMinutes)
                .onChange(of: minutesFieldFocused) { _, focused in
                    if !focused { applyTypedMinutes() }
                }
        } else {
            Text(TimeFormat.expanded(remaining))
                .font(font)
                .foregroundStyle(.white)
                .onTapGesture {
                    guard engine.mode == .timer, engine.state == .idle || engine.state == .finished else { return }
                    typedMinutes = ""
                    isEditingMinutes = true
                    minutesFieldFocused = true
                }
        }
    }

    private func applyTypedMinutes() {
        guard isEditingMinutes else { return }
        isEditingMinutes = false
        if let minutes = Int(typedMinutes), minutes > 0 {
            engine.select(minutes: Double(min(minutes, 999)))
        }
    }

    private func textButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 17, weight: .regular))
                .foregroundStyle(.white)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ContentView(engine: TimerEngine())
}
