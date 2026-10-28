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

    @State private var isEditingMinutes = false
    @State private var typedMinutes = ""
    @FocusState private var minutesFieldFocused: Bool

    private let scale = SliderScale()

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            panel(remaining: engine.remaining(at: context.date))
        }
        .padding(16)
        .frame(width: 320)
        .background(Theme.panel.opacity(0.85))
        .preferredColorScheme(.dark)
    }

    private func panel(remaining: TimeInterval) -> some View {
        let isRunning = engine.state == .running || engine.state == .paused
        return VStack(alignment: .leading, spacing: 12) {
            NotchedSlider(
                fraction: scale.fraction(forSeconds: remaining),
                isRunning: isRunning,
                tickCount: scale.maxMinutes,
                onChange: { engine.select(minutes: Double(scale.minutes(forFraction: $0))) }
            )

            HStack(spacing: 16) {
                if isRunning {
                    textButton("cancel") { engine.cancel() }
                    textButton("restart") { engine.restart() }
                } else {
                    textButton("\(preset1)m") { engine.start(minutes: Double(preset1)) }
                    textButton("\(preset2)m") { engine.start(minutes: Double(preset2)) }
                    textButton("\(preset3)m") { engine.start(minutes: Double(preset3)) }
                }
            }

            HStack(alignment: .lastTextBaseline) {
                mainButton
                Spacer()
                counter(remaining: remaining)
            }
            .frame(minHeight: 72, alignment: .bottom)
        }
    }

    @ViewBuilder
    private var mainButton: some View {
        switch engine.state {
        case .idle:
            textButton("start") { engine.start(minutes: engine.duration / 60) }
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
                    guard engine.state == .idle || engine.state == .finished else { return }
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
