import Foundation

enum CoupleUser: String, CaseIterable, Identifiable, Codable {
    case aaditya
    case tansi

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .aaditya: return "Aaditya"
        case .tansi:   return "Tansi"
        }
    }

    var partner: CoupleUser {
        self == .aaditya ? .tansi : .aaditya
    }

    var avatarEmoji: String {
        switch self {
        case .aaditya: return "🔥"
        case .tansi:   return "✨"
        }
    }

    var defaultPIN: String {
        switch self {
        case .aaditya: return "1111"
        case .tansi:   return "2222"
        }
    }
}

@MainActor
final class AuthService: ObservableObject {
    @Published var currentUser: CoupleUser?
    @Published var errorMessage: String?

    private let userDefaultsKey = "lr_logged_in_user"

    init() {
        // Always show the Netflix-style profile picker on every app launch.
        currentUser = nil
    }

    func loginWithPIN(user: CoupleUser, pin: String) -> Bool {
        let expected = UserDefaults.standard.string(forKey: "lr_pin_\(user.rawValue)") ?? user.defaultPIN
        if pin == expected {
            currentUser = user
            UserDefaults.standard.set(user.rawValue, forKey: userDefaultsKey)
            errorMessage = nil
            LRHaptics.success()
            return true
        } else {
            errorMessage = "Incorrect PIN for \(user.displayName)"
            LRHaptics.warning()
            return false
        }
    }

    func loginWithBiometrics(user: CoupleUser, biometric: BiometricAuthService) async -> Bool {
        await biometric.authenticate(reason: "Sign in as \(user.displayName)")
        if biometric.isUnlocked {
            currentUser = user
            UserDefaults.standard.set(user.rawValue, forKey: userDefaultsKey)
            errorMessage = nil
            LRHaptics.success()
            return true
        } else {
            errorMessage = biometric.lastError ?? "Biometric authentication failed"
            return false
        }
    }

    func logout() {
        currentUser = nil
        UserDefaults.standard.removeObject(forKey: userDefaultsKey)
        LRHaptics.impact(.light)
    }
}
