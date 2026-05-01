import SwiftUI
import SwiftData

struct EntryEditorView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var allTags: [Tag]

    @StateObject private var viewModel = EntryEditorViewModel()

    var existingEntry: JournalEntry? = nil

    private var isEditing: Bool { existingEntry != nil }

    var body: some View {
        NavigationStack {
            Form {
                titleSection
                moodSection
                contentSection
                tagSection
                statsSection
            }
            .navigationTitle(isEditing ? "Edit Entry" : "New Entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(isEditing ? "Save" : "Add") {
                        if isEditing, let entry = existingEntry {
                            viewModel.update(entry, in: modelContext, allTags: allTags)
                        } else {
                            viewModel.saveNew(in: modelContext, allTags: allTags)
                        }
                        dismiss()
                    }
                    .disabled(!viewModel.canSave || viewModel.isSaving)
                    .bold()
                }
            }
            .onAppear {
                if let entry = existingEntry {
                    viewModel.populate(from: entry)
                }
            }
        }
    }

    private var titleSection: some View {
        Section("Title") {
            TextField("What's on your mind?", text: $viewModel.title)
                .font(.headline)
        }
    }

    private var moodSection: some View {
        Section("How are you feeling?") {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(Mood.allCases) { mood in
                        MoodChip(mood: mood, isSelected: viewModel.selectedMood == mood) {
                            viewModel.selectedMood = mood
                        }
                    }
                }
                .padding(.vertical, 4)
            }
            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
        }
    }

    private var contentSection: some View {
        Section("Journal Entry") {
            TextEditor(text: $viewModel.content)
                .frame(minHeight: 160)
                .font(.body)
        }
    }

    private var tagSection: some View {
        Section("Tags") {
            if allTags.isEmpty {
                Text("No tags yet — create some in Tags tab")
                    .foregroundStyle(.secondary)
                    .font(.caption)
            } else {
                FlowTagSelector(tags: allTags, selectedIDs: $viewModel.selectedTagIDs)
            }
        }
    }

    private var statsSection: some View {
        Section {
            HStack {
                Label("\(viewModel.liveWordCount) words", systemImage: "text.alignleft")
                Spacer()
                Label(viewModel.moodSummary, systemImage: "face.smiling")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
    }
}

struct MoodChip: View {
    let mood: Mood
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(mood.emoji)
                    .font(.title2)
                Text(mood.displayName)
                    .font(.caption2)
                    .foregroundStyle(isSelected ? mood.color : .secondary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? mood.color.opacity(0.15) : Color(.systemGray6))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? mood.color : .clear, lineWidth: 2)
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.3), value: isSelected)
    }
}

struct FlowTagSelector: View {
    let tags: [Tag]
    @Binding var selectedIDs: Set<UUID>

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))], alignment: .leading, spacing: 8) {
            ForEach(tags) { tag in
                let isSelected = selectedIDs.contains(tag.id)
                Button {
                    if isSelected {
                        selectedIDs.remove(tag.id)
                    } else {
                        selectedIDs.insert(tag.id)
                    }
                } label: {
                    Text(tag.name)
                        .font(.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(isSelected ? Color(hex: tag.colorHex) : Color(hex: tag.colorHex).opacity(0.15))
                        .foregroundStyle(isSelected ? .white : Color(hex: tag.colorHex))
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 4)
    }
}
