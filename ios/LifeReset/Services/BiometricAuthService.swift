import Foundation
import LocalAuthentication

@MainActor
final class BiometricAuthService: ObservableObject {
    @Published var isUnlocked = false
    @Published var lastError: String?

    var biometricTypeName: String {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            return "Passcode"
        }
        switch context.biometryType {
        case .faceID: return "Face ID"
        case .touchID: return "Touch ID"
        case .opticID: return "Optic ID"
        default: return "Passcode"
        }
    }

    func authenticate(reason: String = "Unlock Life Reset") async {
        let context = LAContext()
        var error: NSError?
        let policy: LAPolicy = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
            ? .deviceOwnerAuthenticationWithBiometrics
            : .deviceOwnerAuthentication

        do {
            let success = try await context.evaluatePolicy(policy, localizedReason: reason)
            isUnlocked = success
            lastError = nil
        } catch {
            isUnlocked = false
            lastError = error.localizedDescription
        }
    }

    func lock() {
        isUnlocked = false
    }
}
