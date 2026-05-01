import SwiftUI
import SwiftData

@MainActor
final class EntryEditorViewModel: ObservableObject {
    @Published var title: String = ""
    @Published var content: String = ""
    @Published var selectedMood: Mood = .neutral
    @Published var selectedTagIDs: Set<UUID> = []
    @Published var isSaving: Bool = false

    var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var liveWordCount: Int {
        JournalEntry.countWords(in: content)
    }

    var moodSummary: String {
        "\(selectedMood.emoji) \(selectedMood.displayName)"
    }

    func populate(from entry: JournalEntry) {
        title = entry.title
        content = entry.content
        selectedMood = entry.mood
        selectedTagIDs = Set(entry.tags.map(\.id))
    }

    func saveNew(in context: ModelContext, allTags: [Tag]) {
        guard canSave else { return }
        isSaving = true
        let entry = JournalEntry(title: title.trimmingCharacters(in: .whitespacesAndNewlines),
                                 content: content,
                                 mood: selectedMood)
        entry.tags = allTags.filter { selectedTagIDs.contains($0.id) }
        entry.updateWordCount()
        context.insert(entry)
        try? context.save()
        isSaving = false
    }

    func update(_ entry: JournalEntry, in context: ModelContext, allTags: [Tag]) {
        guard canSave else { return }
        isSaving = true
        entry.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        entry.content = content
        entry.mood = selectedMood
        entry.tags = allTags.filter { selectedTagIDs.contains($0.id) }
        entry.updateWordCount()
        try? context.save()
        isSaving = false
    }
}
