import SwiftUI

@main
struct LifeResetApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @State private var courses: [Course] = []
    @State private var books: [LearningBook] = []
    @State private var cards: [MotivationalCard] = []
    @State private var tips: [InsightTip] = []

    var body: some View {
        TabView {
            TodayView(cards: cards, tips: tips, courseCount: courses.count, bookCount: books.count)
                .tabItem {
                    Label("Today", systemImage: "sun.max.fill")
                }

            AcademyView(courses: courses)
                .tabItem {
                    Label("Academy", systemImage: "graduationcap.fill")
                }

            LibraryView(books: books)
                .tabItem {
                    Label("Library", systemImage: "books.vertical.fill")
                }

            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.crop.circle")
                }
        }
        .onAppear {
            if courses.isEmpty { courses = AssetLoader.loadCourses() }
            if books.isEmpty { books = AssetLoader.loadBooks() }
            if cards.isEmpty { cards = AssetLoader.loadMotivationalCards() }
            if tips.isEmpty { tips = AssetLoader.loadInsightTips() }
        }
    }
}
