import SwiftUI

struct AcademyView: View {
    let courses: [Course]

    var body: some View {
        NavigationStack {
            List(courses) { course in
                NavigationLink(value: course) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(course.title)
                            .font(.headline)
                        Text(course.description)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                        HStack(spacing: 12) {
                            Text("\(course.lessons.count) lessons")
                            if let mins = course.estimatedMinutes {
                                Text("\(mins) min")
                            }
                        }
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Academy")
            .navigationDestination(for: Course.self) { course in
                CourseDetailView(course: course)
            }
        }
    }
}

struct CourseDetailView: View {
    let course: Course

    var body: some View {
        List(course.lessons) { lesson in
            NavigationLink(value: lesson) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(lesson.title)
                        .font(.subheadline.weight(.semibold))
                    if let subtitle = lesson.subtitle, !subtitle.isEmpty {
                        Text(subtitle)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    if let mins = lesson.estimatedMinutes {
                        Text("\(mins) min")
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                }
                .padding(.vertical, 2)
            }
        }
        .navigationTitle(course.title)
        .navigationDestination(for: Lesson.self) { lesson in
            LessonDetailView(lesson: lesson)
        }
    }
}

struct LessonDetailView: View {
    let lesson: Lesson

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let subtitle = lesson.subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }
                if let takeaway = lesson.keyTakeaway, !takeaway.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("KEY TAKEAWAY")
                            .font(.caption.bold())
                            .foregroundStyle(.tint)
                        Text(takeaway)
                            .font(.body.weight(.medium))
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.tint.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
                }
                if let content = lesson.content, !content.isEmpty {
                    Text(content)
                        .font(.body)
                }
            }
            .padding()
        }
        .navigationTitle(lesson.title)
    }
}
