//
//  FullscreenView.swift
//  Tempo
//

import SwiftUI

/// Tryb pełnoekranowy: ogromny licznik, tytuł zadania, przyciski i wybór stylu kolorów.
/// Spacja i Esc obsługuje kontroler okna (`FullscreenWindowController.handleKeyDown`).
struct FullscreenView: View {
    let engine: TimerEngine
    var onExit: () -> Void = {}
    var onPlayPause: () -> Void = {}
    var onCancel: () -> Void = {}
    var onRestart: () -> Void = {}

    @AppStorage("taskTitle") private var taskTitle = ""
    @AppStorage(FullscreenTheme.storageKey) private var themeID = FullscreenTheme.onyx.rawValue

    private var theme: FullscreenTheme { FullscreenTheme(rawValue: themeID) ?? .onyx }

    var body: some View {
        GeometryReader { geo in
            let height = geo.size.height
            let width = geo.size.width
            ZStack {
                theme.background

                VStack(spacing: height * 0.03) {
                    Spacer(minLength: 0)
                    if !taskTitle.isEmpty {
                        Text(taskTitle)
                            .font(.system(size: min(max(height * 0.06, 28), 72), weight: .regular))
                            .foregroundStyle(theme.secondary)
                            .lineLimit(1)
                            .truncationMode(.tail)
                            .padding(.horizontal, 64)
                    }
                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        Text(engine.display(at: context.date))
                            .font(.system(size: min(height * 0.42, width * 0.2), weight: .light).monospacedDigit())
                            .foregroundStyle(theme.digits)
                            .lineLimit(1)
                            .minimumScaleFactor(0.3)
                    }
                    controls(buttonSize: min(max(height * 0.03, 18), 30))
                        .padding(.top, height * 0.02)
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity)
            }
            .overlay(alignment: .topTrailing) {
                Button(action: onExit) {
                    Image(systemName: "xmark")
                        .font(.system(size: 20, weight: .regular))
                        .foregroundStyle(theme.secondary)
                        .padding(24)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Strings.exitFullScreen)
            }
            .overlay(alignment: .bottomLeading) {
                Text(Strings.fullscreenHint)
                    .font(.system(size: 14))
                    .foregroundStyle(theme.secondary.opacity(0.8))
                    .padding(28)
            }
            .overlay(alignment: .bottomTrailing) {
                themePicker.padding(28)
            }
            .simultaneousGesture(TapGesture().onEnded { AlarmPlayer.shared.stop() })
        }
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private func controls(buttonSize: CGFloat) -> some View {
        HStack(spacing: 20) {
            switch engine.state {
            case .idle:
                pill(Strings.start, icon: "play.fill", size: buttonSize, action: onPlayPause)
            case .running:
                pill(Strings.cancel, icon: nil, size: buttonSize, action: onCancel)
                pill(Strings.restart, icon: nil, size: buttonSize, action: onRestart)
                pill(Strings.pause, icon: "pause.fill", size: buttonSize, action: onPlayPause)
            case .paused:
                pill(Strings.cancel, icon: nil, size: buttonSize, action: onCancel)
                pill(Strings.restart, icon: nil, size: buttonSize, action: onRestart)
                pill(Strings.resume, icon: "play.fill", size: buttonSize, action: onPlayPause)
            case .finished:
                pill(Strings.restart, icon: nil, size: buttonSize, action: onRestart)
            }
        }
    }

    private func pill(_ title: String, icon: String?, size: CGFloat, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if let icon { Image(systemName: icon) }
                Text(title)
            }
            .font(.system(size: size, weight: .regular))
            .foregroundStyle(theme.digits)
            .padding(.horizontal, size * 1.2)
            .padding(.vertical, size * 0.55)
            .overlay(Capsule().stroke(theme.digits.opacity(0.5), lineWidth: 1.5))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private var themePicker: some View {
        HStack(spacing: 14) {
            ForEach(FullscreenTheme.allCases) { option in
                Button {
                    themeID = option.rawValue
                } label: {
                    Circle()
                        .fill(option.background)
                        .overlay(Circle().stroke(option.digits, lineWidth: 2))
                        .frame(width: 22, height: 22)
                        .overlay {
                            if option == theme {
                                Circle().stroke(Color.white, lineWidth: 2).padding(-5)
                            }
                        }
                        .padding(6)
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(option.title)
            }
        }
    }
}
