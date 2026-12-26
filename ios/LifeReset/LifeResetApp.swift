import SwiftUI

@main
struct LifeResetApp: App {
    @StateObject private var auth = AuthService()

    var body: some Scene {
        WindowGroup {
            Group {
                if auth.currentUser != nil {
                    MainTabView(auth: auth)
                } else {
                    LoginView(auth: auth)
                }
            }
            .preferredColorScheme(.dark)
        }
    }
}
