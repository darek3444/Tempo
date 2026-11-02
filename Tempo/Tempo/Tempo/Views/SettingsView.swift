//
//  SettingsView.swift
//  Tempo
//

import SwiftUI

struct SettingsView: View {
    static let width: CGFloat = 300

    @AppStorage("preset1Minutes") private var preset1 = 5
    @AppStorage("preset2Minutes") private var preset2 = 10
    @AppStorage("preset3Minutes") private var preset3 = 25
    @AppStorage("alarmVolume") private var alarmVolume = 0.8
    @AppStorage("autoMuteAfter5s") private var autoMute = true
    @AppStorage(AlarmSound.storageKey) private var alarmSoundID = AlarmSound.beep.rawValue
    @AppStorage(FullscreenTheme.storageKey) private var fullscreenThemeID = FullscreenTheme.onyx.rawValue
    @AppStorage("menuBarStyle") private var menuBarStyle = "expanded"
    @AppStorage("increaseContrast") private var increaseContrast = false
    @AppStorage("showFloatingWindow") private var showFloatingWindow = true
    @AppStorage("launchAtLogin") private var launchAtLogin = false
    @AppStorage("floatingWindowScale") private var floatingScale = 1.0

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                label(Strings.timerPresets)
                HStack(spacing: 8) {
                    NumberField(value: $preset1)
                    NumberField(value: $preset2)
                    NumberField(value: $preset3)
                }
            }

            divider

            VStack(alignment: .leading, spacing: 6) {
                label(Strings.alarmVolume)
                HStack(spacing: 6) {
                    Image(systemName: "speaker.fill").foregroundStyle(Theme.textSecondary)
                    Slider(value: $alarmVolume, in: 0...1)
                    Image(systemName: "speaker.wave.3.fill").foregroundStyle(Theme.textSecondary)
                }
                .font(.system(size: 11))
                checkbox(Strings.autoMute, isOn: $autoMute)
                VStack(alignment: .leading, spacing: 6) {
                    label(Strings.alarmSound)
                    Picker("", selection: $alarmSoundID) {
                        ForEach(AlarmSound.allCases) { sound in
                            Text(sound.title).tag(sound.rawValue)
                        }
                    }
                    .labelsHidden()
                    .pickerStyle(.radioGroup)
                    .horizontalRadioGroupLayout()
                    .font(.system(size: 13))
                    .onChange(of: alarmSoundID) { _, new in
                        AlarmPlayer.shared.preview(AlarmSound(rawValue: new) ?? .beep)
                    }
                }
                VStack(alignment: .leading, spacing: 6) {
                    label(Strings.fullscreenStyle)
                    Picker("", selection: $fullscreenThemeID) {
                        ForEach(FullscreenTheme.allCases) { theme in
                            Text(theme.title).tag(theme.rawValue)
                        }
                    }
                    .labelsHidden()
                    .pickerStyle(.radioGroup)
                    .horizontalRadioGroupLayout()
                    .font(.system(size: 13))
                }
            }

            divider

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 10) {
                    label(Strings.menuBarIcon)
                    Picker("", selection: $menuBarStyle) {
                        Text(Strings.compact).tag("compact")
                        Text(Strings.expanded).tag("expanded")
                    }
                    .labelsHidden()
                    .pickerStyle(.radioGroup)
                    .horizontalRadioGroupLayout()
                    .font(.system(size: 13))
                }
                checkbox(Strings.increaseContrast, isOn: $increaseContrast)
            }

            divider

            VStack(alignment: .leading, spacing: 6) {
                checkbox(Strings.showFloatingWindow, isOn: $showFloatingWindow)
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        label(Strings.floatingWindowSize)
                        Spacer()
                        Text("\(Int((FloatingMetrics.clamp(floatingScale) * 100).rounded()))%")
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.textSecondary)
                            .monospacedDigit()
                    }
                    Slider(value: $floatingScale, in: FloatingMetrics.minScale...FloatingMetrics.maxScale)
                }
                checkbox(Strings.launchAtLogin, isOn: launchAtLoginBinding)
            }
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 18)
        .padding(.top, 38)
        .padding(.bottom, 18)
        .frame(width: Self.width)
        .contentShape(Rectangle())
        .gesture(WindowDragGesture())
        .preferredColorScheme(.dark)
        .onAppear { launchAtLogin = LoginItem.isEnabled }
    }

    private var launchAtLoginBinding: Binding<Bool> {
        Binding(
            get: { launchAtLogin },
            set: { wanted in
                LoginItem.set(wanted)
                launchAtLogin = LoginItem.isEnabled
            }
        )
    }

    private var divider: some View {
        Rectangle().fill(Theme.divider).frame(height: 1)
    }

    private func label(_ text: String) -> some View {
        Text(text).font(.system(size: 13, weight: .regular))
    }

    private func checkbox(_ title: String, isOn: Binding<Bool>) -> some View {
        Toggle(title, isOn: isOn)
            .toggleStyle(.checkbox)
            .font(.system(size: 13))
    }
}

struct NumberField: View {
    @Binding var value: Int
    var range: ClosedRange<Int> = 1...999

    var body: some View {
        HStack(spacing: 2) {
            TextField("", value: $value, format: .number)
                .textFieldStyle(.plain)
                .multilineTextAlignment(.center)
                .font(.system(size: 13))
                .frame(minWidth: 24)
            Stepper("", value: $value, in: range)
                .labelsHidden()
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 4)
        .background(Theme.field, in: RoundedRectangle(cornerRadius: 8))
        .onChange(of: value) { _, newValue in
            let clamped = min(max(newValue, range.lowerBound), range.upperBound)
            if clamped != newValue { value = clamped }
        }
    }
}
