import SwiftUI

struct SurveyFlow: Codable {
    let startPageId: String
    let pages: [SurveyPage]
}

struct SurveyPage: Identifiable, Codable {
    let id: String
    let title: String?
    let type: String?
    let defaultNextPageId: String?
    let section: String?
    let options: [SurveyOption]?
}

struct SurveyOption: Identifiable, Codable {
    var id: String { value ?? label ?? title ?? UUID().uuidString }
    let label: String?
    let title: String?
    let value: String?
    let nextPageId: String?

    var displayText: String {
        label ?? title ?? value ?? "Option"
    }
}

struct SurveyView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var flow: SurveyFlow?
    @State private var currentPageId: String?
    @State private var answers: [String: String] = [:]

    private var currentPage: SurveyPage? {
        guard let flow, let id = currentPageId else { return nil }
        return flow.pages.first { $0.id == id }
    }

    var body: some View {
        NavigationStack {
            Group {
                if let page = currentPage {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            if let section = page.section, !section.isEmpty {
                                Text(section.uppercased())
                                    .font(.caption.bold())
                                    .foregroundStyle(.secondary)
                            }

                            Text(page.title ?? page.id)
                                .font(.title2.bold())

                            if let options = page.options, !options.isEmpty {
                                VStack(spacing: 12) {
                                    ForEach(options) { option in
                                        Button {
                                            answers[page.id] = option.value ?? option.displayText
                                            advance(to: option.nextPageId ?? page.defaultNextPageId)
                                        } label: {
                                            HStack {
                                                Text(option.displayText)
                                                    .foregroundStyle(.primary)
                                                Spacer()
                                                Image(systemName: "chevron.right")
                                                    .font(.caption)
                                                    .foregroundStyle(.secondary)
                                            }
                                            .padding()
                                            .background(.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            } else {
                                Button("Continue") {
                                    advance(to: page.defaultNextPageId)
                                }
                                .buttonStyle(.borderedProminent)
                            }
                        }
                        .padding()
                    }
                } else {
                    VStack(spacing: 16) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 56))
                            .foregroundStyle(.green)
                        Text("Survey Complete")
                            .font(.title2.bold())
                        Text("Answered \(answers.count) questions.")
                            .foregroundStyle(.secondary)
                        Button("Done") { dismiss() }
                            .buttonStyle(.borderedProminent)
                    }
                    .padding()
                }
            }
            .navigationTitle("Onboarding")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .onAppear {
                if flow == nil, let loaded = AssetLoader.load("survey_flow_v6", as: SurveyFlow.self) {
                    flow = loaded
                    currentPageId = loaded.startPageId
                }
            }
        }
    }

    private func advance(to nextId: String?) {
        guard let nextId, flow?.pages.contains(where: { $0.id == nextId }) == true else {
            currentPageId = nil
            return
        }
        currentPageId = nextId
    }
}
