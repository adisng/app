import SwiftUI
import AVFoundation

struct ToolsView: View {
    @ObservedObject var engine: GameEngine
    @ObservedObject var auth: AuthService
    let books: [LearningBook]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: LRTheme.gutter) {
                    Text("Tools")
                        .font(LRTheme.display())

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        NavigationLink { FocusTimerView(engine: engine) } label: {
                            ToolTile(icon: "timer", title: "Focus Timer", subtitle: "25 / 5 Pomodoro")
                        }
                        NavigationLink { ScreenBlockerView(engine: engine) } label: {
                            ToolTile(icon: "shield.fill", title: "Screen Blocker", subtitle: "\(engine.program.user.blockedApps.count) apps")
                        }
                        NavigationLink { MeditationView(engine: engine) } label: {
                            ToolTile(icon: "wind", title: "Meditation", subtitle: "Breathing guide")
                        }
                        NavigationLink { LibraryView(books: books) } label: {
                            ToolTile(icon: "books.vertical.fill", title: "Books", subtitle: "\(books.count) summaries")
                        }
                        NavigationLink { WorkoutCounterView(engine: engine) } label: {
                            ToolTile(icon: "dumbbell.fill", title: "Workout", subtitle: "Sets & reps")
                        }
                        NavigationLink { TrackersView(engine: engine) } label: {
                            ToolTile(icon: "drop.fill", title: "Trackers", subtitle: "Water, sleep, weight")
                        }
                    }

                    NavigationLink { SettingsView(engine: engine, auth: auth) } label: {
                        HStack {
                            Label("Settings", systemImage: "gearshape.fill")
                                .font(.headline)
                                .foregroundStyle(.white)
                            Spacer()
                            Image(systemName: "chevron.right").foregroundStyle(LRTheme.textSecond)
                        }
                        .padding()
                        .lrCard()
                    }
                }
                .padding(LRTheme.screenPadding)
            }
            .background(LRTheme.canvas)
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

private struct ToolTile: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(LRTheme.accent)
                .frame(width: 44, height: 44)
                .background(LRTheme.accentDim, in: RoundedRectangle(cornerRadius: 12))
            Text(title).font(.headline).foregroundStyle(.white)
            Text(subtitle).font(.caption).foregroundStyle(LRTheme.textSecond)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .lrCard()
    }
}

struct FocusTimerView: View {
    @ObservedObject var engine: GameEngine
    @State private var secondsLeft = 25 * 60
    @State private var running = false
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 24) {
            Text(String(format: "%02d:%02d", secondsLeft / 60, secondsLeft % 60))
                .font(.system(size: 64, weight: .bold, design: .monospaced))
                .foregroundStyle(.white)
            HStack(spacing: 12) {
                Button(running ? "Pause" : "Start") { running.toggle() }
                    .buttonStyle(LRPrimaryButtonStyle())
                Button("Reset") { running = false; secondsLeft = 25 * 60 }
                    .buttonStyle(.bordered)
            }
            .padding(.horizontal)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(LRTheme.canvas)
        .navigationTitle("Focus Timer")
        .onReceive(timer) { _ in
            guard running else { return }
            if secondsLeft > 0 {
                secondsLeft -= 1
            } else {
                running = false
                engine.addXP(25)
            }
        }
    }
}

struct ScreenBlockerView: View {
    @ObservedObject var engine: GameEngine
    private let apps = ["Instagram", "TikTok", "YouTube", "X / Twitter", "Reddit", "Snapchat"]

    var body: some View {
        List {
            Section("Distraction Apps (UI Preview)") {
                ForEach(apps, id: \.self) { app in
                    let isBlocked = engine.program.user.blockedApps.contains(app)
                    Toggle(app, isOn: Binding(
                        get: { isBlocked },
                        set: { on in
                            if on { engine.program.user.blockedApps.append(app) }
                            else { engine.program.user.blockedApps.removeAll { $0 == app } }
                        }
                    ))
                    .tint(LRTheme.accent)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(LRTheme.canvas)
        .navigationTitle("Screen Blocker")
    }
}

struct MeditationView: View {
    @ObservedObject var engine: GameEngine
    @State private var inhale = true
    private let synthesizer = AVSpeechSynthesizer()

    var body: some View {
        VStack(spacing: 32) {
            Circle()
                .stroke(LRTheme.accent, lineWidth: 10)
                .frame(width: inhale ? 200 : 120, height: inhale ? 200 : 120)
                .animation(.easeInOut(duration: 4).repeatForever(autoreverses: true), value: inhale)
                .onAppear { inhale.toggle() }

            Text(inhale ? "Breathe In" : "Breathe Out")
                .font(LRTheme.title(24))

            Button("Finish Session (+15 XP)") {
                engine.addXP(15)
            }
            .buttonStyle(LRPrimaryButtonStyle())
            .padding(.horizontal)

            Button("Voice Guide") {
                let utterance = AVSpeechUtterance(string: "Breathe in slowly for four seconds, then exhale gently.")
                synthesizer.speak(utterance)
            }
            .font(.subheadline)
            .foregroundStyle(LRTheme.accent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(LRTheme.canvas)
        .navigationTitle("Meditation")
    }
}

struct WorkoutCounterView: View {
    @ObservedObject var engine: GameEngine
    @State private var sets = 0
    @State private var reps = 10

    var body: some View {
        VStack(spacing: 24) {
            Text("Sets Completed").lrCaptionStyle()
            Text("\(sets)").font(.system(size: 64, weight: .black)).foregroundStyle(LRTheme.accent)
            Stepper("Reps per set: \(reps)", value: $reps, in: 1...100)
                .padding()
                .lrCard()
            Button("Complete Set (+10 XP)") {
                sets += 1
                engine.addXP(10)
            }
            .buttonStyle(LRPrimaryButtonStyle())
        }
        .padding(LRTheme.screenPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(LRTheme.canvas)
        .navigationTitle("Workout")
    }
}
