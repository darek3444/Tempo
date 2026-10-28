//
//  SettingsView.swift
//  Tempo
//

import SwiftUI

struct SettingsView: View {
    @AppStorage("preset1Minutes") private var preset1 = 5
    @AppStorage("preset2Minutes") private var preset2 = 10
    @AppStorage("preset3Minutes") private var preset3 = 25
    @AppStorage("focusMinutes") private var focusMinutes = 25
    @AppStorage("shortBreakMinutes") private var shortBreakMinutes = 5
    @AppStorage("longBreakMinutes") private var longBreakMinutes = 15
    @AppStorage("cyclesBeforeLongBreak") private var cycles = 4
    @AppStorage("alarmVolume") private var alarmVolume = 0.8
    @AppStorage("autoMuteAfter5s") private var autoMute = true
    @AppStorage("menuBarStyle") private var menuBarStyle = "expanded"
    @AppStorage("increaseContrast") private var increaseContrast = false
    @AppStorage("showFloatingWindow") private var showFloatingWindow = true
    @AppStorage("launchAtLogin") private var launchAtLogin = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                label("timer presets (min):")
                HStack(spacing: 12) {
                    NumberField(value: $preset1)
                    NumberField(value: $preset2)
                    NumberField(value: $preset3)
                }
            }

            divider

            VStack(alignment: .leading, spacing: 8) {
                label("pomodoro (min):")
                HStack(spacing: 12) {
                    captioned("focus") { NumberField(value: $focusMinutes) }
                    captioned("break") { NumberField(value: $shortBreakMinutes) }
                    captioned("long break") { NumberField(value: $longBreakMinutes) }
                    captioned("cycles") { NumberField(value: $cycles, range: 1...12) }
                }
            }

            divider

            VStack(alignment: .leading, spacing: 8) {
                label("alarm volume:")
                HStack(spacing: 8) {
                    Image(systemName: "speaker.fill").foregroundStyle(Theme.textSecondary)
                    Slider(value: $alarmVolume, in: 0...1)
                    Image(systemName: "speaker.wave.3.fill").foregroundStyle(Theme.textSecondary)
                }
                Toggle("automatically mute after 5 seconds", isOn: $autoMute)
                    .toggleStyle(.checkbox)
                    .font(.system(size: 15))
            }

            divider

            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 12) {
                    label("menu bar icon:")
                    Picker("", selection: $menuBarStyle) {
                        Text("compact").tag("compact")
                        Text("expanded").tag("expanded")
                    }
                    .labelsHidden()
                    .pickerStyle(.radioGroup)
                    .horizontalRadioGroupLayout()
                    .font(.system(size: 15))
                }
                Toggle("increase contrast", isOn: $increaseContrast)
                    .toggleStyle(.checkbox)
                    .font(.system(size: 15))
            }

            divider

            VStack(alignment: .leading, spacing: 8) {
                Toggle("show floating window", isOn: $showFloatingWindow)
                    .toggleStyle(.checkbox)
                    .font(.system(size: 15))
                Toggle("launch at login", isOn: launchAtLoginBinding)
                    .toggleStyle(.checkbox)
                    .font(.system(size: 15))
            }
        }
        .foregroundStyle(.white)
        .padding(24)
        .frame(width: 380)
        .background(Theme.panel)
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
        Text(text).font(.system(size: 15, weight: .regular))
    }

    private func captioned<Content: View>(_ caption: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(caption)
                .font(.system(size: 12, weight: .regular))
                .foregroundStyle(Theme.textSecondary)
            content()
        }
    }
}

struct NumberField: View {
    @Binding var value: Int
    var range: ClosedRange<Int> = 1...999

    var body: some View {
        HStack(spacing: 4) {
            TextField("", value: $value, format: .number)
                .textFieldStyle(.plain)
                .multilineTextAlignment(.center)
                .font(.system(size: 15))
                .frame(minWidth: 28)
            Stepper("", value: $value, in: range)
                .labelsHidden()
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Theme.field, in: RoundedRectangle(cornerRadius: 8))
        .onChange(of: value) { _, newValue in
            let clamped = min(max(newValue, range.lowerBound), range.upperBound)
            if clamped != newValue { value = clamped }
        }
    }
}
