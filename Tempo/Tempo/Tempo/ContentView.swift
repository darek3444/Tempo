//
//  ContentView.swift
//  Tempo
//
//  Created by Darek Strzepek on 28/10/2026.
//

import SwiftUI

struct ContentView: View {
    static let width: CGFloat = 270

    let engine: TimerEngine

    @AppStorage("preset1Minutes") private var preset1 = 5
    @AppStorage("preset2Minutes") private var preset2 = 10
    @AppStorage("preset3Minutes") private var preset3 = 25
    @AppStorage("taskTitle") private var taskTitle = ""
    @AppStorage("showFloatingWindow") private var showFloatingWindow = true

    @State private var isEditingMinutes = false
    @State private var typedMinutes = ""
    @FocusState private var minutesFieldFocused: Bool

    private let scale = SliderScale()

    private var isRunning: Bool {
        engine.state == .running || engine.state == .paused
    }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            panel(at: context.date)
        }
        .padding(14)
        .frame(width: Self.width)
        .contentShape(Rectangle())
        .gesture(WindowDragGesture())
        .preferredColorScheme(.dark)
        .simultaneousGesture(TapGesture().onEnded { AlarmPlayer.shared.stop() })
    }

    private func panel(at date: Date) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            TextField(
                "",
                text: $taskTitle,
                prompt: Text("what are you working on?").foregroundStyle(Theme.textSecondary)
            )
            .textFieldStyle(.plain)
            .font(.system(size: 13, weight: .regular))
            .foregroundStyle(.white)
            .lineLimit(1)

            if engine.mode == .timer {
                NotchedSlider(
                    fraction: scale.fraction(forSeconds: engine.remaining(at: date)),
                    markerColor: isRunning ? Theme.accent : .white,
                    isInteractive: !isRunning,
                    tickCount: scale.maxMinutes,
                    onChange: { engine.select(minutes: Double(scale.minutes(forFraction: $0))) }
                )
            } else {
                Color.clear.frame(height: 26)
            }

            HStack(spacing: 14) {
                topRow
                Spacer()
                optionsMenu
            }

            HStack(alignment: .lastTextBaseline) {
                mainButton
                Spacer()
                counter(at: date)
            }
            .frame(minHeight: 56, alignment: .bottom)
        }
    }

    @ViewBuilder
    private var topRow: some View {
        if isRunning {
            textButton("cancel") { engine.cancel() }
            textButton("restart") { engine.restart() }
        } else if engine.mode == .timer {
            textButton("\(preset1)m") { engine.start(minutes: Double(preset1)) }
            textButton("\(preset2)m") { engine.start(minutes: Double(preset2)) }
            textButton("\(preset3)m") { engine.start(minutes: Double(preset3)) }
        }
    }

    private var optionsMenu: some View {
        Menu {
            Picker("", selection: Binding(get: { engine.mode }, set: { engine.setMode($0) })) {
                Text("timer").tag(TimerMode.timer)
                Text("stopwatch").tag(TimerMode.stopwatch)
            }
            .pickerStyle(.inline)
            Divider()
            Toggle("show floating window", isOn: $showFloatingWindow)
            Button("settings...") { AppActions.openSettings() }
            Divider()
            Button("quit") { AppActions.quit() }
        } label: {
            Text("...")
                .font(.system(size: 15, weight: .regular))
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
                if engine.mode == .stopwatch {
                    engine.startStopwatch()
                } else {
                    engine.start(minutes: engine.duration / 60)
                }
            }
            .disabled(engine.mode == .timer && engine.duration <= 0)
        case .running:
            textButton("pause") { engine.pause() }
        case .paused:
            textButton("resume") { engine.resume() }
        case .finished:
            textButton("restart") { engine.restart() }
        }
    }

    @ViewBuilder
    private func counter(at date: Date) -> some View {
        let font = Font.system(size: 44, weight: .light).monospacedDigit()
        if isEditingMinutes {
            TextField("", text: $typedMinutes)
                .textFieldStyle(.plain)
                .font(font)
                .multilineTextAlignment(.trailing)
                .focused($minutesFieldFocused)
                .frame(width: 150)
                .onSubmit(applyTypedMinutes)
                .onChange(of: minutesFieldFocused) { _, focused in
                    if !focused { applyTypedMinutes() }
                }
        } else {
            Text(engine.display(at: date))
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
                .font(.system(size: 15, weight: .regular))
                .foregroundStyle(.white)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ContentView(engine: TimerEngine())
}
