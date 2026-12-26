import Foundation
import HealthKit

@MainActor
final class HealthKitService: ObservableObject {
    private let store = HKHealthStore()

    @Published var isAuthorized = false
    @Published var todaySteps: Int = 0
    @Published var todayDistanceKm: Double = 0
    @Published var todayExerciseMinutes: Int = 0
    @Published var lastError: String?

    var isAvailable: Bool {
        HKHealthStore.isHealthDataAvailable()
    }

    private var readTypes: Set<HKObjectType> {
        var types = Set<HKObjectType>()
        if let steps = HKObjectType.quantityType(forIdentifier: .stepCount) { types.insert(steps) }
        if let distance = HKObjectType.quantityType(forIdentifier: .distanceWalkingRunning) { types.insert(distance) }
        if let exercise = HKObjectType.quantityType(forIdentifier: .appleExerciseTime) { types.insert(exercise) }
        if let sleep = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) { types.insert(sleep) }
        return types
    }

    func requestAuthorization() async {
        guard isAvailable else {
            lastError = "HealthKit is not available on this device."
            return
        }
        do {
            try await store.requestAuthorization(toShare: [], read: readTypes)
            isAuthorized = true
            lastError = nil
            await fetchTodaySummary()
        } catch {
            lastError = error.localizedDescription
        }
    }

    func fetchTodaySummary() async {
        guard isAvailable else { return }
        let startOfDay = Calendar.current.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: Date(), options: .strictStartDate)

        if let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount) {
            todaySteps = Int(await sum(for: stepType, unit: .count(), predicate: predicate))
        }
        if let distType = HKQuantityType.quantityType(forIdentifier: .distanceWalkingRunning) {
            todayDistanceKm = await sum(for: distType, unit: .meterUnit(with: .kilo), predicate: predicate)
        }
        if let exType = HKQuantityType.quantityType(forIdentifier: .appleExerciseTime) {
            todayExerciseMinutes = Int(await sum(for: exType, unit: .minute(), predicate: predicate))
        }
    }

    private func sum(for type: HKQuantityType, unit: HKUnit, predicate: NSPredicate) async -> Double {
        await withCheckedContinuation { continuation in
            let query = HKStatisticsQuery(quantityType: type, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, result, _ in
                let value = result?.sumQuantity()?.doubleValue(for: unit) ?? 0
                continuation.resume(returning: value)
            }
            store.execute(query)
        }
    }
}
