import SwiftUI
import PhotosUI

struct CoupleView: View {
    @ObservedObject var engine: GameEngine
    @ObservedObject var sync: FirestoreSyncService
    let currentUser: CoupleUser
    @State private var messages: [ChatMessage] = []
    @State private var reactions: [UUID: String] = [:]
    @State private var savedIds: Set<UUID> = []
    @State private var replyingTo: ChatMessage?
    @State private var draft = ""
    @State private var partnerIsTyping = false
    @State private var lastNotifiedCount = 0
    @State private var showSearch = false
    @State private var searchQuery = ""
    @State private var snapStreak = 0
    @State private var snaps: [ProgressSnap] = []
    @State private var showStickers = false
    @State private var isAtBottom = true
    @State private var chatImageItem: PhotosPickerItem?
    @State private var imageBubbles: [UUID: UIImage] = [:]
    @State private var stickerImportItems: [PhotosPickerItem] = []
    @State private var customStickers: [UIImage] = []

    private let quickReactions = ["❤️", "🔥", "💪", "😂", "👏"]
    private let stickers = ["🔥", "💪", "🏆", "❤️", "🥳", "👑", "⚡️", "💯", "😘", "🥹", "🚀", "🎯"]
    private let quickNudges = ["Miss you ❤️", "Drink water 💧", "Proud of you! 🔥", "Call me? 📞"]

    private var displayedMessages: [ChatMessage] {
        let active = messages.filter {
            Calendar.current.isDateInToday($0.timestamp) || savedIds.contains($0.id)
        }
        let q = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return active }
        return active.filter { $0.text.lowercased().contains(q) }
    }

    private var myLevel: Int { engine.level }
    private var partnerLevel: Int { max(1, (engine.partnerXP / 100) + 1) }

    var body: some View {
        VStack(spacing: 0) {
            // 2-User Head-to-Head Header
            VStack(spacing: 12) {
                HStack {
                    Text("Us")
                        .font(LRTheme.display(28))
                    Spacer()
                    Button {
                        withAnimation(.easeOut(duration: 0.2)) {
                            showSearch.toggle()
                            if !showSearch { searchQuery = "" }
                        }
                        LRHaptics.impact(.light)
                    } label: {
                        Image(systemName: showSearch ? "xmark.circle.fill" : "magnifyingglass")
                            .font(.subheadline.bold())
                            .foregroundStyle(LRTheme.textSecond)
                            .frame(width: 34, height: 34)
                            .background(LRTheme.card, in: Circle())
                            .overlay(Circle().stroke(LRTheme.border, lineWidth: 1))
                    }
                    HStack(spacing: 6) {
                        Circle()
                            .fill(sync.isConnected ? LRTheme.success : LRTheme.textDisabled)
                            .frame(width: 7, height: 7)
                        Text(sync.isConnected ? "LIVE" : "LOCAL")
                            .font(.system(size: 10, weight: .bold))
                            .tracking(0.8)
                            .foregroundStyle(sync.isConnected ? LRTheme.success : LRTheme.textSecond)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(LRTheme.card, in: Capsule())
                    .overlay(Capsule().stroke(LRTheme.border, lineWidth: 1))
                }

                if showSearch {
                    TextField("Search messages...", text: $searchQuery)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(LRTheme.card, in: RoundedRectangle(cornerRadius: 10))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(LRTheme.border, lineWidth: 1))
                        .foregroundStyle(.white)
                }

                HStack(spacing: 12) {
                    CoupleScoreCard(
                        name: engine.program.user.name,
                        level: myLevel,
                        xp: engine.totalXP,
                        streak: engine.streak,
                        todayXP: engine.todayXP,
                        accent: LRTheme.accent
                    )
                    CoupleScoreCard(
                        name: engine.partnerName,
                        level: partnerLevel,
                        xp: engine.partnerXP,
                        streak: engine.partnerStreak,
                        todayXP: engine.partnerTodayXP,
                        accent: .pink
                    )
                }

                HStack(spacing: 10) {
                    Button {
                        engine.addXP(10)
                    } label: {
                        Text("+10 XP")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(LRTheme.accent, in: RoundedRectangle(cornerRadius: 12))
                            .foregroundStyle(.white)
                    }
                    Button {
                        sendRaw("Just hit Lv \(myLevel) with \(engine.totalXP) XP! 🔥")
                    } label: {
                        Text("Share Win 🎉")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(LRTheme.accentDim, in: RoundedRectangle(cornerRadius: 12))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(LRTheme.accent, lineWidth: 1))
                            .foregroundStyle(LRTheme.accent)
                    }
                }
            }
            .padding(.horizontal, LRTheme.screenPadding)
            .padding(.top, 8)
            .padding(.bottom, 12)

            Divider().overlay(LRTheme.border)

            // Snapchat-style progress picture streaks
            ProgressSnapStrip(
                currentUserName: currentUser.displayName,
                snapStreak: $snapStreak,
                snaps: $snaps
            )
            .background(LRTheme.card.opacity(0.6))

            Divider().overlay(LRTheme.border)

            // iMessage-style chat thread
            ScrollViewReader { proxy in
                ZStack(alignment: .bottomTrailing) {
                    ScrollView {
                        LazyVStack(spacing: 6) {
                            Text("Messages refresh daily · Saved stay")
                                .font(.caption2.bold())
                                .foregroundStyle(LRTheme.textSecond)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(LRTheme.card, in: Capsule())
                                .padding(.bottom, 4)

                            if displayedMessages.isEmpty {
                                VStack(spacing: 8) {
                                    Image(systemName: "bubble.left.and.bubble.right.fill")
                                        .font(.title2)
                                        .foregroundStyle(LRTheme.textDisabled)
                                    Text(searchQuery.isEmpty ? "Say hi to \(engine.partnerName) 👋" : "No matching messages")
                                        .font(.subheadline)
                                        .foregroundStyle(LRTheme.textSecond)
                                }
                                .padding(.top, 48)
                            }

                            ForEach(displayedMessages) { msg in
                                IMessageBubble(
                                    message: msg,
                                    isMe: msg.senderId == currentUser.rawValue,
                                    image: imageBubbles[msg.id],
                                    reaction: reactions[msg.id],
                                    isSaved: savedIds.contains(msg.id),
                                    onReact: { emoji in
                                        withAnimation(.spring(response: 0.25, dampingFraction: 0.6)) {
                                            reactions[msg.id] = emoji
                                        }
                                        LRHaptics.impact(.light)
                                    },
                                    onSave: {
                                        if savedIds.contains(msg.id) { savedIds.remove(msg.id) }
                                        else { savedIds.insert(msg.id) }
                                        LRHaptics.impact(.light)
                                    },
                                    onReply: {
                                        replyingTo = msg
                                        LRHaptics.impact(.light)
                                    },
                                    onDelete: msg.senderId == currentUser.rawValue ? {
                                        withAnimation(.easeOut(duration: 0.2)) {
                                            messages.removeAll { $0.id == msg.id }
                                        }
                                        LRHaptics.impact(.light)
                                    } : nil,
                                    quickReactions: quickReactions
                                )
                                .id(msg.id)
                                .transition(.move(edge: .bottom).combined(with: .opacity))
                            }

                            if partnerIsTyping {
                                HStack {
                                    TypingIndicatorBubble()
                                    Spacer()
                                }
                                .id("typing")
                                .transition(.opacity.combined(with: .scale(scale: 0.9, anchor: .leading)))
                            }

                            Color.clear
                                .frame(height: 1)
                                .id("bottom")
                                .onAppear { withAnimation(.easeOut(duration: 0.18)) { isAtBottom = true } }
                                .onDisappear { withAnimation(.easeOut(duration: 0.18)) { isAtBottom = false } }
                        }
                        .padding()
                    }
                    .scrollDismissesKeyboard(.interactively)
                    .onChange(of: messages.count) {
                        if let last = displayedMessages.last {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                    proxy.scrollTo(last.id, anchor: .bottom)
                                }
                            }
                        }
                    }
                    .onAppear {
                        if let last = displayedMessages.last {
                            proxy.scrollTo(last.id, anchor: .bottom)
                        }
                    }
                    .onChange(of: partnerIsTyping) {
                        if partnerIsTyping {
                            withAnimation(.easeOut(duration: 0.2)) {
                                proxy.scrollTo("typing", anchor: .bottom)
                            }
                        }
                    }

                    // Auto-hiding jump-to-bottom button
                    if !displayedMessages.isEmpty && !isAtBottom {
                        Button {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                proxy.scrollTo("bottom", anchor: .bottom)
                            }
                            LRHaptics.impact(.light)
                        } label: {
                            Image(systemName: "chevron.down")
                                .font(.caption.bold())
                                .foregroundStyle(.white)
                                .frame(width: 34, height: 34)
                                .background(LRTheme.card, in: Circle())
                                .overlay(Circle().stroke(LRTheme.border, lineWidth: 1.5))
                        }
                        .padding(.trailing, 14)
                        .padding(.bottom, 10)
                        .transition(.scale.combined(with: .opacity))
                        .accessibilityLabel("Jump to latest message")
                    }
                }
            }

            if let replying = replyingTo {
                HStack {
                    Text("Replying to: \(replying.text)")
                        .font(.caption)
                        .foregroundStyle(LRTheme.textSecond)
                        .lineLimit(1)
                    Spacer()
                    Button { replyingTo = nil } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(LRTheme.textSecond)
                    }
                }
                .padding(.horizontal, LRTheme.screenPadding)
                .padding(.vertical, 6)
                .background(LRTheme.card)
            }

            Divider().overlay(LRTheme.border)

            // Quick nudge chips
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(quickNudges, id: \.self) { nudge in
                        Button {
                            sendRaw(nudge)
                        } label: {
                            Text(nudge)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(LRTheme.card, in: Capsule())
                                .overlay(Capsule().stroke(LRTheme.border, lineWidth: 1))
                        }
                    }
                }
                .padding(.horizontal, LRTheme.screenPadding)
                .padding(.top, 8)
            }

            // Sticker picker drawer
            if showStickers {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("STICKERS").lrCaptionStyle()
                        Spacer()
                        PhotosPicker(selection: $stickerImportItems, maxSelectionCount: 12, matching: .images) {
                            Label("Import Pack", systemImage: "plus.circle.fill")
                                .font(.caption.bold())
                                .foregroundStyle(LRTheme.accent)
                        }
                    }
                    .padding(.horizontal, LRTheme.screenPadding)

                    if !customStickers.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(Array(customStickers.enumerated()), id: \.offset) { _, stickerImg in
                                    Button {
                                        let msg = ChatMessage(
                                            id: UUID(),
                                            senderId: currentUser.rawValue,
                                            senderName: currentUser.displayName,
                                            text: "Sticker",
                                            timestamp: Date()
                                        )
                                        imageBubbles[msg.id] = stickerImg
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                            messages.append(msg)
                                        }
                                        sync.sendChatMessage(msg)
                                        withAnimation(.easeOut(duration: 0.2)) { showStickers = false }
                                        LRHaptics.impact(.light)
                                    } label: {
                                        Image(uiImage: stickerImg)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 56, height: 56)
                                            .clipShape(RoundedRectangle(cornerRadius: 12))
                                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(LRTheme.border, lineWidth: 1))
                                    }
                                }
                            }
                            .padding(.horizontal, LRTheme.screenPadding)
                        }
                    }

                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 10) {
                        ForEach(stickers, id: \.self) { sticker in
                            Button {
                                sendRaw(sticker)
                                withAnimation(.easeOut(duration: 0.2)) { showStickers = false }
                            } label: {
                                Text(sticker)
                                    .font(.system(size: 32))
                                    .frame(maxWidth: .infinity, minHeight: 46)
                                    .background(LRTheme.card, in: RoundedRectangle(cornerRadius: 12))
                            }
                        }
                    }
                    .padding(.horizontal, LRTheme.screenPadding)
                }
                .padding(.vertical, 8)
            }

            // iMessage-style composer
            HStack(spacing: 8) {
                PhotosPicker(selection: $chatImageItem, matching: .images) {
                    Image(systemName: "photo.fill")
                        .font(.title3)
                        .foregroundStyle(LRTheme.accent)
                }

                Button {
                    withAnimation(.easeOut(duration: 0.2)) { showStickers.toggle() }
                    LRHaptics.impact(.light)
                } label: {
                    Image(systemName: showStickers ? "face.smiling.inverse" : "face.smiling")
                        .font(.title3)
                        .foregroundStyle(LRTheme.accent)
                }

                TextField("iMessage \(engine.partnerName)...", text: $draft)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(LRTheme.card, in: Capsule())
                    .overlay(Capsule().stroke(LRTheme.border, lineWidth: 1))
                    .foregroundStyle(.white)
                    .submitLabel(.send)
                    .onSubmit(sendMessage)
                    .onChange(of: draft) {
                        let typing = !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                        sync.setTyping(user: currentUser, isTyping: typing)
                    }

                Button(action: sendMessage) {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 32))
                        .foregroundStyle(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? LRTheme.textDisabled : Color(hex: 0x0A84FF))
                }
                .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(.horizontal, LRTheme.screenPadding)
            .padding(.vertical, 10)
        }
        .background(LRTheme.canvas)
        .onChange(of: stickerImportItems) {
            guard !stickerImportItems.isEmpty else { return }
            let items = stickerImportItems
            stickerImportItems = []
            Task {
                var loaded: [UIImage] = []
                for item in items {
                    if let data = try? await item.loadTransferable(type: Data.self),
                       let img = UIImage(data: data) {
                        loaded.append(img)
                    }
                }
                await MainActor.run {
                    for img in loaded {
                        customStickers.append(img)
                        if let jpeg = img.jpegData(compressionQuality: 0.45) {
                            sync.saveSticker(user: currentUser, imageBase64: jpeg.base64EncodedString())
                        }
                    }
                    LRHaptics.success()
                }
            }
        }
        .onChange(of: chatImageItem) {
            guard let item = chatImageItem else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let img = UIImage(data: data) {
                    await MainActor.run {
                        let msg = ChatMessage(
                            id: UUID(),
                            senderId: currentUser.rawValue,
                            senderName: currentUser.displayName,
                            text: "📷 Photo",
                            timestamp: Date()
                        )
                        imageBubbles[msg.id] = img
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            messages.append(msg)
                        }
                        sync.sendChatMessage(msg)
                        chatImageItem = nil
                        LRHaptics.success()
                    }
                }
            }
        }
        .onAppear {
            NotificationService.requestAuthorization()
            sync.listenChatMessages { incoming in
                if lastNotifiedCount > 0, incoming.count > lastNotifiedCount,
                   let newest = incoming.last,
                   newest.senderId != currentUser.rawValue {
                    NotificationService.sendMessageNotification(from: newest.senderName, body: newest.text)
                }
                lastNotifiedCount = incoming.count
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    messages = incoming
                }
            }
            sync.listenPartnerTyping(partner: currentUser.partner) { typing in
                withAnimation(.easeOut(duration: 0.2)) {
                    partnerIsTyping = typing
                }
            }
            sync.listenUserStickers(user: currentUser) { base64List in
                let decoded = base64List.compactMap { Data(base64Encoded: $0) }.compactMap { UIImage(data: $0) }
                if !decoded.isEmpty {
                    customStickers = decoded
                }
            }
        }
    }

    private func sendMessage() {
        let raw = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !raw.isEmpty else { return }
        let text = replyingTo.map { "↩︎ \"\($0.text.prefix(24))\"\n\(raw)" } ?? raw
        sendRaw(text)
        draft = ""
        replyingTo = nil
        sync.setTyping(user: currentUser, isTyping: false)
    }

    private func sendRaw(_ text: String) {
        let msg = ChatMessage(id: UUID(), senderId: currentUser.rawValue, senderName: currentUser.displayName, text: text, timestamp: Date())
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            messages.append(msg)
        }
        sync.sendChatMessage(msg)
        LRHaptics.impact(.light)
    }
}

private struct CoupleScoreCard: View {
    let name: String
    let level: Int
    let xp: Int
    let streak: Int
    let todayXP: Int
    let accent: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(name).font(.headline).foregroundStyle(.white)
                Spacer()
                Text("Lv \(level)")
                    .font(.caption.bold())
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(accent.opacity(0.18), in: Capsule())
                    .foregroundStyle(accent)
            }
            ProgressView(value: Double(xp % 100) / 100.0)
                .tint(accent)
            HStack {
                Text("\(xp) XP")
                Spacer()
                Text("🔥 \(streak)d")
            }
            .font(.caption)
            .foregroundStyle(LRTheme.textSecond)
            Text("Today: +\(todayXP) XP")
                .font(.caption2.bold())
                .foregroundStyle(accent)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .lrCard()
    }
}

private struct IMessageBubble: View {
    let message: ChatMessage
    let isMe: Bool
    let image: UIImage?
    let reaction: String?
    let isSaved: Bool
    let onReact: (String) -> Void
    let onSave: () -> Void
    let onReply: () -> Void
    let onDelete: (() -> Void)?
    let quickReactions: [String]

    private var isSticker: Bool {
        image == nil && message.text.count <= 2 && message.text.unicodeScalars.allSatisfy { $0.properties.isEmoji }
    }

    var body: some View {
        HStack {
            if isMe { Spacer(minLength: 48) }
            VStack(alignment: isMe ? .trailing : .leading, spacing: 3) {
                Group {
                    if let image {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 210, height: 210)
                            .clipShape(RoundedRectangle(cornerRadius: 18))
                    } else if isSticker {
                        Text(message.text)
                            .font(.system(size: 56))
                            .padding(.vertical, 2)
                    } else {
                        Text(message.text)
                            .font(LRTheme.body)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .background(isMe ? Color(hex: 0x0A84FF) : Color(hex: 0x262629), in: RoundedRectangle(cornerRadius: 18))
                            .foregroundStyle(.white)
                    }
                }
                    .overlay(alignment: isMe ? .topLeading : .topTrailing) {
                        if let reaction {
                            Text(reaction)
                                .font(.caption)
                                .padding(4)
                                .background(LRTheme.canvas, in: Circle())
                                .overlay(Circle().stroke(LRTheme.border, lineWidth: 1))
                                .offset(x: isMe ? -10 : 10, y: -10)
                        }
                    }
                    .contextMenu {
                        ForEach(quickReactions, id: \.self) { emoji in
                            Button(emoji) { onReact(emoji) }
                        }
                        Button(isSaved ? "Unsave" : "Save in Chat", systemImage: isSaved ? "bookmark.slash" : "bookmark.fill") { onSave() }
                        Button("Reply", systemImage: "arrowshape.turn.up.left") { onReply() }
                        Button("Copy", systemImage: "doc.on.doc") {
                            UIPasteboard.general.string = message.text
                        }
                        if let onDelete {
                            Button("Unsend", systemImage: "trash", role: .destructive) {
                                onDelete()
                            }
                        }
                    }

                HStack(spacing: 4) {
                    if isSaved {
                        Image(systemName: "bookmark.fill")
                            .font(.caption2)
                            .foregroundStyle(LRTheme.accent)
                    }
                    Text(message.timestamp, style: .time)
                        .font(.caption2)
                        .foregroundStyle(LRTheme.textSecond)
                    if isMe {
                        Text("· Delivered")
                            .font(.caption2)
                            .foregroundStyle(LRTheme.textSecond.opacity(0.75))
                    }
                }
                .padding(.horizontal, 4)
            }
            if !isMe { Spacer(minLength: 48) }
        }
    }
}

private struct TypingIndicatorBubble: View {
    @State private var animate = false

    var body: some View {
        HStack(spacing: 5) {
            ForEach(0..<3) { idx in
                Circle()
                    .fill(LRTheme.textSecond)
                    .frame(width: 7, height: 7)
                    .offset(y: animate ? -4 : 2)
                    .animation(
                        .easeInOut(duration: 0.45)
                            .repeatForever(autoreverses: true)
                            .delay(Double(idx) * 0.14),
                        value: animate
                    )
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(Color(hex: 0x262629), in: Capsule())
        .onAppear { animate = true }
    }
}
