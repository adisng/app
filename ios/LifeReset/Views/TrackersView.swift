import SwiftUI

struct TrackersView: View {
    @ObservedObject var engine: GameEngine
    @StateObject private var health = HealthKitService()
    @State private var mealInput = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: LRTheme.gutter) {
                // Water
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Label("Water", systemImage: "drop.fill").foregroundStyle(.cyan)
                        Spacer()
                        Text("\(engine.waterGlasses) / \(engine.waterGoal) glasses")
                            .font(.subheadline.bold())
                    }
                    ProgressView(value: Double(engine.waterGlasses), total: Double(engine.waterGoal))
                        .tint(.cyan)
                    Button("+1 Glass (+5 XP)") {
                        engine.waterGlasses += 1
                        engine.addXP(5)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.cyan)
                    .controlSize(.small)
                }
                .padding()
                .lrCard()

                // Sleep
                VStack(alignment: .leading, spacing: 10) {
                    Label("Sleep", systemImage: "moon.stars.fill").foregroundStyle(.purple)
                    Stepper(String(format: "%.1f hours", engine.sleepHours), value: $engine.sleepHours, in: 0...14, step: 0.5)
                    if health.isAuthorized {
                        Text("HealthKit steps today: \(health.todaySteps)")
                            .font(.caption)
                            .foregroundStyle(LRTheme.textSecond)
                    } else {
                        Button("Import from HealthKit") {
                            Task { await health.requestAuthorization() }
                        }
                        .font(.caption.bold())
                        .foregroundStyle(LRTheme.accent)
                    }
                }
                .padding()
                .lrCard()

                // Weight
                VStack(alignment: .leading, spacing: 10) {
                    Label("Weight", systemImage: "scalemass.fill").foregroundStyle(LRTheme.accent)
                    Stepper(String(format: "%.1f kg", engine.weightKg), value: $engine.weightKg, in: 30...200, step: 0.5)
                }
                .padding()
                .lrCard()

                // Meals
                VStack(alignment: .leading, spacing: 10) {
                    Label("Meals", systemImage: "fork.knife").foregroundStyle(LRTheme.success)
                    HStack {
                        TextField("Log a meal (e.g. Oats + eggs)", text: $mealInput)
                            .padding(10)
                            .background(LRTheme.canvas, in: RoundedRectangle(cornerRadius: 10))
                        Button("Add") {
                            let t = mealInput.trimmingCharacters(in: .whitespaces)
                            guard !t.isEmpty else { return }
                            engine.mealsLogged.append(t)
                            mealInput = ""
                            engine.addXP(5)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(LRTheme.success)
                    }
                    ForEach(engine.mealsLogged, id: \.self) { meal in
                        Text("• \(meal)").font(.subheadline).foregroundStyle(LRTheme.textSecond)
                    }
                }
                .padding()
                .lrCard()
            }
            .padding(LRTheme.screenPadding)
        }
        .background(LRTheme.canvas)
        .navigationTitle("Trackers")
    }
}
