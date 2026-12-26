import Foundation
import UserNotifications

enum NotificationService {
    static func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error {
                print("[Notifications] permission error: \(error.localizedDescription)")
            } else {
                print("[Notifications] granted=\(granted)")
            }
        }
    }

    static func sendMessageNotification(from senderName: String, body: String) {
        let content = UNMutableNotificationContent()
        content.title = senderName
        content.body = body
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil // deliver immediately
        )
        UNUserNotificationCenter.current().add(request)
    }
}
