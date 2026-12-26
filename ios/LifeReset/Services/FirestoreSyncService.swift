import Foundation
import SwiftUI

#if canImport(FirebaseCore) && canImport(FirebaseFirestore)
import FirebaseCore
import FirebaseFirestore
#endif

/// Local-first sync service for 2-user couple state (Aaditya & Tansi).
/// Automatically activates real-time Firestore sync once you:
/// 1. Add Firebase iOS SDK (`https://github.com/firebase/firebase-ios-sdk`) in Xcode
/// 2. Drop your `GoogleService-Info.plist` into `ios/LifeReset/`
@MainActor
final class FirestoreSyncService: ObservableObject {
    @Published var isConnected = false
    @Published var lastSyncError: String?

    private let coupleRoomId = "aaditya_tansi"

    func configureIfAvailable() {
        #if canImport(FirebaseCore)
        if FirebaseApp.app() == nil,
           Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist") != nil {
            FirebaseApp.configure()
        }
        isConnected = (FirebaseApp.app() != nil)
        print("[FirestoreSync] configured, isConnected=\(isConnected)")
        #else
        isConnected = false
        print("[FirestoreSync] FirebaseCore not imported")
        #endif
    }

    func pushScore(user: CoupleUser, xp: Int, streak: Int, todayXP: Int) {
        #if canImport(FirebaseFirestore)
        guard isConnected else { return }
        let db = Firestore.firestore()
        db.collection("couples").document(coupleRoomId)
            .collection("scores").document(user.rawValue)
            .setData([
                "name": user.displayName,
                "xp": xp,
                "streak": streak,
                "todayXP": todayXP,
                "updatedAt": FieldValue.serverTimestamp()
            ], merge: true) { [weak self] error in
                Task { @MainActor in
                    self?.lastSyncError = error?.localizedDescription
                }
            }
        #endif
    }

    func listenPartnerScore(
        partner: CoupleUser,
        onUpdate: @escaping (_ xp: Int, _ streak: Int, _ todayXP: Int) -> Void
    ) {
        #if canImport(FirebaseFirestore)
        guard isConnected else { return }
        let db = Firestore.firestore()
        db.collection("couples").document(coupleRoomId)
            .collection("scores").document(partner.rawValue)
            .addSnapshotListener { snapshot, error in
                guard let data = snapshot?.data(), error == nil else { return }
                let xp = data["xp"] as? Int ?? 0
                let streak = data["streak"] as? Int ?? 0
                let todayXP = data["todayXP"] as? Int ?? 0
                Task { @MainActor in
                    onUpdate(xp, streak, todayXP)
                }
            }
        #endif
    }

    func sendChatMessage(_ message: ChatMessage) {
        #if canImport(FirebaseFirestore)
        guard isConnected else {
            print("[FirestoreSync] sendChatMessage skipped: not connected")
            return
        }
        let db = Firestore.firestore()
        db.collection("couples").document(coupleRoomId)
            .collection("messages").document(message.id.uuidString)
            .setData([
                "id": message.id.uuidString,
                "senderId": message.senderId,
                "senderName": message.senderName,
                "text": message.text,
                "timestamp": Timestamp(date: message.timestamp)
            ]) { [weak self] error in
                if let error {
                    print("[FirestoreSync] sendChatMessage error: \(error.localizedDescription)")
                }
                Task { @MainActor in
                    self?.lastSyncError = error?.localizedDescription
                }
            }
        #endif
    }

    func listenChatMessages(onUpdate: @escaping ([ChatMessage]) -> Void) {
        #if canImport(FirebaseFirestore)
        guard isConnected else {
            print("[FirestoreSync] listenChatMessages skipped: not connected")
            return
        }
        let db = Firestore.firestore()
        db.collection("couples").document(coupleRoomId)
            .collection("messages")
            .order(by: "timestamp", descending: false)
            .addSnapshotListener { [weak self] snapshot, error in
                if let error {
                    print("[FirestoreSync] listenChatMessages error: \(error.localizedDescription)")
                    Task { @MainActor in
                        self?.lastSyncError = error.localizedDescription
                    }
                    return
                }
                guard let docs = snapshot?.documents else { return }
                let decoded: [ChatMessage] = docs.compactMap { doc in
                    let d = doc.data()
                    guard let idStr = d["id"] as? String,
                          let uuid = UUID(uuidString: idStr),
                          let senderId = d["senderId"] as? String,
                          let senderName = d["senderName"] as? String,
                          let text = d["text"] as? String,
                          let ts = d["timestamp"] as? Timestamp else { return nil }
                    return ChatMessage(
                        id: uuid,
                        senderId: senderId,
                        senderName: senderName,
                        text: text,
                        timestamp: ts.dateValue()
                    )
                }
                print("[FirestoreSync] received \(decoded.count) messages")
                Task { @MainActor in
                    onUpdate(decoded)
                }
            }
        #endif
    }

    func setTyping(user: CoupleUser, isTyping: Bool) {
        #if canImport(FirebaseFirestore)
        guard isConnected else { return }
        Firestore.firestore()
            .collection("couples").document(coupleRoomId)
            .collection("typing").document(user.rawValue)
            .setData([
                "isTyping": isTyping,
                "updatedAt": FieldValue.serverTimestamp()
            ], merge: true)
        #endif
    }

    func listenPartnerTyping(partner: CoupleUser, onUpdate: @escaping (Bool) -> Void) {
        #if canImport(FirebaseFirestore)
        guard isConnected else { return }
        Firestore.firestore()
            .collection("couples").document(coupleRoomId)
            .collection("typing").document(partner.rawValue)
            .addSnapshotListener { snapshot, _ in
                let isTyping = snapshot?.data()?["isTyping"] as? Bool ?? false
                Task { @MainActor in
                    onUpdate(isTyping)
                }
            }
        #endif
    }

    func saveSticker(user: CoupleUser, imageBase64: String) {
        #if canImport(FirebaseFirestore)
        guard isConnected else { return }
        let id = UUID().uuidString
        Firestore.firestore()
            .collection("couples").document(coupleRoomId)
            .collection("users").document(user.rawValue)
            .collection("stickers").document(id)
            .setData([
                "id": id,
                "data": imageBase64,
                "createdAt": FieldValue.serverTimestamp()
            ])
        #endif
    }

    func listenUserStickers(user: CoupleUser, onUpdate: @escaping ([String]) -> Void) {
        #if canImport(FirebaseFirestore)
        guard isConnected else { return }
        Firestore.firestore()
            .collection("couples").document(coupleRoomId)
            .collection("users").document(user.rawValue)
            .collection("stickers")
            .order(by: "createdAt", descending: false)
            .addSnapshotListener { snapshot, _ in
                let list = snapshot?.documents.compactMap { $0.data()["data"] as? String } ?? []
                Task { @MainActor in
                    onUpdate(list)
                }
            }
        #endif
    }
}
