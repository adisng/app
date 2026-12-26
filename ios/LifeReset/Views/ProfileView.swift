import SwiftUI

struct ProfileView: View {
    @StateObject private var health = HealthKitService()
    @StateObject private var auth = BiometricAuthService()
    @State private var showSurvey = false

    var body: some View {
        NavigationStack {
            List {
                Section("Onboarding") {
                    Button {
                        showSurvey = true
                    } label: {
                        Label("Start Survey", systemImage: "list.clipboard")
                    }
                }

                Section("HealthKit") {
                    if health.isAuthorized {
                        LabeledContent("Steps Today", value: "\(health.todaySteps)")
                        LabeledContent("Distance", value: String(format: "%.2f km", health.todayDistanceKm))
                        LabeledContent("Exercise", value: "\(health.todayExerciseMinutes) min")
                        Button("Refresh") {
                            Task { await health.fetchTodaySummary() }
                        }
                    } else {
                        Button("Connect HealthKit") {
                            Task { await health.requestAuthorization() }
                        }
                    }
                    if let error = health.lastError {
                        Text(error).font(.caption).foregroundStyle(.red)
                    }
                }

                Section("Security") {
                    Button {
                        Task { await auth.authenticate() }
                    } label: {
                        Label(
                            auth.isUnlocked ? "Unlocked with \(auth.biometricTypeName)" : "Unlock with \(auth.biometricTypeName)",
                            systemImage: auth.isUnlocked ? "lock.open.fill" : "faceid"
                        )
                    }
                    if let error = auth.lastError {
                        Text(error).font(.caption).foregroundStyle(.red)
                    }
                }

                Section("App Info") {
                    LabeledContent("Bundle Name", value: "Life Reset")
                    LabeledContent("Reference Version", value: "6.6.8")
                }
            }
            .navigationTitle("Profile")
            .sheet(isPresented: $showSurvey) {
                SurveyView()
            }
        }
    }
}
