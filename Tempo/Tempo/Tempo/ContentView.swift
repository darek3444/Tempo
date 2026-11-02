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
    var onSizeChange: (CGSize) -> Void = { _ in }

    @AppStorage("preset1Minutes") private var preset1 = 5
    @AppStorage("preset2Minutes") private var preset2 = 10
    @AppStorage("preset3Minutes") private var preset3 = 25
    @AppStorage("taskTitle") private var taskTitle = ""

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
        .onGeometryChange(for: CGSize.self, of: { $0.size }) { onSizeChange($0) }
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
                prompt: Text(Strings.titlePlaceholder).foregroundStyle(Theme.textSecondary)
            )
            .textFieldStyle(.plain)
            .font(.system(size: PanelMetrics.titleFont, weight: .regular))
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
            textButton(Strings.cancel) { engine.cancel() }
            textButton(Strings.restart) { engine.restart() }
        } else if engine.mode == .timer {
            textButton("\(preset1)m") { engine.start(minutes: Double(preset1)) }
            textButton("\(preset2)m") { engine.start(minutes: Double(preset2)) }
            textButton("\(preset3)m") { engine.start(minutes: Double(preset3)) }
        }
    }

    private var optionsMenu: some View {
        Button {
            OptionsMenu.show(engine: engine)
        } label: {
            Text("...")
                .font(.system(size: PanelMetrics.buttonFont, weight: .regular))
                .foregroundStyle(Theme.textSecondary)
                .padding(.horizontal, 4)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var mainButton: some View {
        switch engine.state {
        case .idle:
            textButton(Strings.start) {
                if engine.mode == .stopwatch {
                    engine.startStopwatch()
                } else {
                    engine.start(minutes: engine.duration / 60)
                }
            }
            .disabled(engine.mode == .timer && engine.duration <= 0)
        case .running:
            textButton(Strings.pause) { engine.pause() }
        case .paused:
            textButton(Strings.resume) { engine.resume() }
        case .finished:
            textButton(Strings.restart) { engine.restart() }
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
                .font(.system(size: PanelMetrics.buttonFont, weight: .regular))
                .foregroundStyle(.white)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ContentView(engine: TimerEngine())
}
