import EmberCore
import SwiftUI

/// The settings window: the same settings as the menu, laid out for a window rather than
/// reusing the menu's items (whose separators and status lines look out of place in a form).
struct SettingsView: View {
    @Bindable var model: AppModel

    var body: some View {
        Form {
            Section {
                Toggle(isOn: $model.settings.isEnabled) {
                    Text("Enable Ember")
                    Text(verbatim: "\(model.statusTitle) · \(model.statusDetail)")
                }
                if model.decision.darkeningNeedsLidSleepDisabled, !model.closedLidSupportReady {
                    Text("Displays stay on with the lid closed until closed-lid support is set up.")
                        .foregroundStyle(.secondary)
                }
                if let error = model.errorMessage {
                    Text(error)
                        .foregroundStyle(.red)
                }
            }

            Section("When on Power") {
                ProfileToggles(profile: $model.settings.onPower)
            }

            Section("When on Battery") {
                ProfileToggles(profile: $model.settings.onBattery)
                Picker("Stop on Battery Below", selection: $model.settings.batteryFloorPercent) {
                    Text("Off").tag(Int?.none)
                    ForEach([10, 20, 30], id: \.self) { percent in
                        Text(percent.formatted(.percent)).tag(Int?.some(percent))
                    }
                }
            }

            Section("Closed-Lid Support") {
                LabeledContent {
                    if model.closedLidSupportReady {
                        Button("Remove…") { model.removeClosedLidSupport() }
                    } else {
                        Button("Set Up…") { model.setUpClosedLidSupport() }
                    }
                } label: {
                    Text(model.closedLidSupportReady ? "Ready" : "Not set up")
                    Text("Needed to turn displays off with the lid closed, and to keep running without an external display.")
                }
            }

            Section {
                Toggle("Launch at Login", isOn: Binding(
                    get: { model.launchAtLogin },
                    set: { model.setLaunchAtLogin($0) }
                ))
            } footer: {
                HStack {
                    Button("Turn Displays Off Now") { model.darkenDisplaysNow() }
                    Spacer()
                    Button("Quit Ember") { NSApplication.shared.terminate(nil) }
                }
            }
        }
        .formStyle(.grouped)
        // Fits small laptop screens; the form scrolls when it is longer.
        .frame(width: 460, height: 680)
    }
}
