import SwiftUI

struct SettingsView: View {
    @ObservedObject var engine: GameEngine
    @ObservedObject var auth: AuthService
    @StateObject private var biometric = BiometricAuthService()
    @State private var notificationsEnabled = true

    var body: some View {
        List {
            Section("Profile") {
                TextField("Your name", text: $engine.program.user.name)
                TextField("Avatar emoji", text: $engine.program.user.avatarEmoji)
                TextField("Partner name", text: $engine.partnerName)
                TextField("Wake time (e.g. 07:00)", text: $engine.program.user.wakeTime)
                TextField("Sleep time (e.g. 23:00)", text: $engine.program.user.sleepTime)
            }

            Section("Your Trackers (Editable)") {
                Stepper("Water goal: \(engine.waterGoal) glasses", value: $engine.waterGoal, in: 1...20)
                Stepper("Water today: \(engine.waterGlasses) glasses", value: $engine.waterGlasses, in: 0...30)
                Stepper(String(format: "Sleep: %.1f hours", engine.sleepHours), value: $engine.sleepHours, in: 0...14, step: 0.5)
                Stepper(String(format: "Weight: %.1f kg", engine.weightKg), value: $engine.weightKg, in: 0...200, step: 0.5)
            }

            Section("Program") {
                Toggle("Hard Mode (penalties)", isOn: Binding(
                    get: { engine.program.user.difficulty == .hard },
                    set: { engine.program.user.difficulty = $0 ? .hard : .normal }
                ))
                .tint(LRTheme.danger)

                Toggle("Daily Notifications", isOn: $notificationsEnabled)
                    .tint(LRTheme.accent)
            }

            Section("Security") {
                Button {
                    Task { await biometric.authenticate() }
                } label: {
                    Label(
                        biometric.isUnlocked ? "Unlocked (\(biometric.biometricTypeName))" : "Test \(biometric.biometricTypeName)",
                        systemImage: biometric.isUnlocked ? "lock.open.fill" : "faceid"
                    )
                }

                Button(role: .destructive) {
                    auth.logout()
                } label: {
                    Label("Switch User / Log Out", systemImage: "rectangle.portrait.and.arrow.right")
                }
            }

            Section("App Info") {
                LabeledContent("Mode", value: "2-User Personal")
                LabeledContent("Version", value: "1.0")
            }
        }
        .scrollContentBackground(.hidden)
        .background(LRTheme.canvas)
        .navigationTitle("Settings")
    }
}
