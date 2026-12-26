import SwiftUI

struct MainTabView: View {
    @ObservedObject var auth: AuthService
    @StateObject private var engine = GameEngine()
    @StateObject private var sync = FirestoreSyncService()
    @State private var selectedTab: LRTab = .today
    @State private var books: [LearningBook] = []
    @State private var cards: [MotivationalCard] = []
    @State private var tips: [InsightTip] = []
    @State private var showShortSurvey = false

    var body: some View {
        ZStack(alignment: .bottom) {
            LRTheme.canvas.ignoresSafeArea()

            Group {
                switch selectedTab {
                case .today:
                    TodayView(engine: engine)
                case .journey:
                    JourneyView(engine: engine)
                case .progress:
                    ProgressScreenView(engine: engine)
                case .couple:
                    CoupleView(engine: engine, sync: sync, currentUser: auth.currentUser ?? .aaditya)
                case .tools:
                    ToolsView(engine: engine, auth: auth, books: books)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.bottom, 74)

            if let xp = engine.lastXPToast {
                Text("+\(xp) XP")
                    .font(.headline.bold())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .background(LRTheme.accent, in: Capsule())
                    .padding(.bottom, 88)
                    .transition(.scale.combined(with: .opacity))
            }

            LRFloatingTabBar(selectedTab: $selectedTab)
        }
        .onAppear {
            sync.configureIfAvailable()
            if let user = auth.currentUser {
                engine.program.user.name = user.displayName
                engine.program.user.avatarEmoji = user.avatarEmoji
                engine.partnerName = user.partner.displayName
                sync.listenPartnerScore(partner: user.partner) { xp, streak, todayXP in
                    engine.partnerXP = xp
                    engine.partnerStreak = streak
                    engine.partnerTodayXP = todayXP
                }
                let surveyKey = "lr_survey_done_\(user.rawValue)"
                if !UserDefaults.standard.bool(forKey: surveyKey) {
                    showShortSurvey = true
                }
            }
            if books.isEmpty { books = AssetLoader.loadBooks() }
            if cards.isEmpty { cards = AssetLoader.loadMotivationalCards() }
            if tips.isEmpty { tips = AssetLoader.loadInsightTips() }
        }
        .onChange(of: engine.totalXP) {
            if let user = auth.currentUser {
                sync.pushScore(user: user, xp: engine.totalXP, streak: engine.streak, todayXP: engine.todayXP)
            }
        }
        .fullScreenCover(isPresented: $showShortSurvey) {
            ShortSurveyView(userName: auth.currentUser?.displayName ?? "You") { goals, tasks, hobbies, difficulty in
                engine.program.user.goals = goals
                engine.program.user.difficulty = difficulty
                for task in tasks {
                    engine.addQuickTask(title: task, category: goals.first ?? .focus, tier: .normal)
                }
                for hobby in hobbies {
                    engine.addQuickTask(title: "Hobby: \(hobby)", category: .mind, tier: .easy)
                }
                if let user = auth.currentUser {
                    UserDefaults.standard.set(true, forKey: "lr_survey_done_\(user.rawValue)")
                }
                showShortSurvey = false
            }
        }
    }
}
