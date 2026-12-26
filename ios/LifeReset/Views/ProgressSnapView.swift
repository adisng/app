import SwiftUI
import PhotosUI

struct ProgressSnap: Identifiable {
    let id = UUID()
    let senderName: String
    let image: UIImage
    let caption: String
    let timestamp: Date
}

struct ProgressSnapStrip: View {
    let currentUserName: String
    @Binding var snapStreak: Int
    @Binding var snaps: [ProgressSnap]

    @State private var selectedItem: PhotosPickerItem?
    @State private var viewingSnap: ProgressSnap?
    @State private var lastSnapDay: Int = -1

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("Progress Snaps", systemImage: "camera.fill")
                    .font(.caption.bold())
                    .foregroundStyle(.white)
                Spacer()
                HStack(spacing: 4) {
                    if snaps.isEmpty {
                        Text("⌛")
                            .font(.caption2)
                    }
                    Image(systemName: "flame.fill")
                        .foregroundStyle(LRTheme.accent)
                    Text("\(snapStreak)")
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(LRTheme.accentDim, in: Capsule())
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    PhotosPicker(selection: $selectedItem, matching: .images) {
                        VStack(spacing: 4) {
                            ZStack {
                                Circle()
                                    .fill(LRTheme.card)
                                    .frame(width: 56, height: 56)
                                    .overlay(
                                        Circle()
                                            .stroke(LRTheme.accent, style: StrokeStyle(lineWidth: 2, dash: [5, 3]))
                                    )
                                Image(systemName: "plus")
                                    .font(.headline.bold())
                                    .foregroundStyle(LRTheme.accent)
                            }
                            Text("Add Snap")
                                .font(.caption2)
                                .foregroundStyle(LRTheme.textSecond)
                        }
                    }

                    ForEach(snaps.filter { Date().timeIntervalSince($0.timestamp) < 86400 }) { snap in
                        Button {
                            viewingSnap = snap
                            LRHaptics.impact(.light)
                        } label: {
                            VStack(spacing: 4) {
                                Image(uiImage: snap.image)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 56, height: 56)
                                    .clipShape(Circle())
                                    .overlay(Circle().stroke(LRTheme.accent, lineWidth: 2.5))
                                Text(snap.senderName)
                                    .font(.caption2)
                                    .foregroundStyle(.white)
                                    .lineLimit(1)
                            }
                        }
                    }
                }
            }
        }
        .padding(.horizontal, LRTheme.screenPadding)
        .padding(.vertical, 8)
        .onChange(of: selectedItem) {
            guard let item = selectedItem else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    await MainActor.run {
                        let snap = ProgressSnap(
                            senderName: currentUserName,
                            image: image,
                            caption: "Daily check-in 🔥",
                            timestamp: Date()
                        )
                        snaps.insert(snap, at: 0)
                        let today = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 0
                        if today != lastSnapDay {
                            snapStreak += 1
                            lastSnapDay = today
                        }
                        LRHaptics.success()
                        selectedItem = nil
                    }
                }
            }
        }
        .fullScreenCover(item: $viewingSnap) { snap in
            ZStack(alignment: .topTrailing) {
                Color.black.ignoresSafeArea()
                VStack(spacing: 12) {
                    Spacer()
                    Image(uiImage: snap.image)
                        .resizable()
                        .scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    VStack(spacing: 4) {
                        Text("\(snap.senderName) · \(snap.timestamp, style: .time)")
                            .font(.caption.bold())
                            .foregroundStyle(.white.opacity(0.8))
                        Text(snap.caption)
                            .font(.subheadline)
                            .foregroundStyle(.white)
                    }
                    Spacer()
                }
                .padding()

                Button {
                    viewingSnap = nil
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title)
                        .foregroundStyle(.white.opacity(0.85))
                        .padding()
                }
            }
        }
    }
}
