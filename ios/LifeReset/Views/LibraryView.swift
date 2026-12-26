import SwiftUI

struct LibraryView: View {
    let books: [LearningBook]
    @State private var query = ""

    private var filteredBooks: [LearningBook] {
        guard !query.trimmingCharacters(in: .whitespaces).isEmpty else { return books }
        let q = query.lowercased()
        return books.filter {
            $0.title.lowercased().contains(q) ||
            $0.author.lowercased().contains(q) ||
            ($0.category?.lowercased().contains(q) ?? false)
        }
    }

    var body: some View {
        NavigationStack {
            List(filteredBooks) { book in
                NavigationLink(value: book) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(book.title)
                            .font(.headline)
                        Text(book.author)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        HStack(spacing: 10) {
                            if let category = book.category {
                                Text(category)
                            }
                            if let readTime = book.readTime {
                                Text(readTime)
                            }
                        }
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                    }
                    .padding(.vertical, 4)
                }
            }
            .searchable(text: $query, prompt: "Search books or authors")
            .navigationTitle("Library")
            .navigationDestination(for: LearningBook.self) { book in
                BookDetailView(book: book)
            }
        }
    }
}

struct BookDetailView: View {
    let book: LearningBook

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(book.title)
                        .font(.title2.bold())
                    Text("by \(book.author)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                if let reason = book.readReason, !reason.isEmpty {
                    Text(reason)
                        .font(.body)
                }

                if let points = book.keyPoints, !points.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Key Points")
                            .font(.headline)
                        ForEach(points, id: \.self) { point in
                            Label(point, systemImage: "checkmark.circle.fill")
                                .font(.subheadline)
                        }
                    }
                }
            }
            .padding()
        }
        .navigationTitle(book.category ?? "Book")
    }
}
