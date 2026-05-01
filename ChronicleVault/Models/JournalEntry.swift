import SwiftData
import Foundation

@Model
final class JournalEntry {
    @Attribute(.unique) var id: UUID
    var title: String
    var content: String
    var moodRaw: String
    var date: Date
    var isFavorite: Bool
    var wordCount: Int

    @Relationship(deleteRule: .nullify)
    var tags: [Tag] = []

    var mood: Mood {
        get { Mood(rawValue: moodRaw) ?? .neutral }
        set { moodRaw = newValue.rawValue }
    }

    var readingTime: Int {
        max(1, wordCount / 200)
    }

    var formattedDate: String {
        date.formatted(date: .abbreviated, time: .shortened)
    }

    var dayOfWeek: String {
        date.formatted(.dateTime.weekday(.wide))
    }

    init(title: String = "", content: String = "", mood: Mood = .neutral) {
        self.id = UUID()
        self.title = title
        self.content = content
        self.moodRaw = mood.rawValue
        self.date = Date()
        self.isFavorite = false
        self.wordCount = JournalEntry.countWords(in: content)
    }

    func updateWordCount() {
        wordCount = JournalEntry.countWords(in: content)
    }

    static func countWords(in text: String) -> Int {
        text.components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .count
    }
}
