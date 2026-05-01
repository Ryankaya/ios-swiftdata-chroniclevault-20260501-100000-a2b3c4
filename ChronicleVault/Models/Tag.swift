import SwiftData
import Foundation

@Model
final class Tag {
    @Attribute(.unique) var id: UUID
    var name: String
    var colorHex: String

    @Relationship(inverse: \JournalEntry.tags)
    var entries: [JournalEntry] = []

    init(name: String, colorHex: String = "#007AFF") {
        self.id = UUID()
        self.name = name
        self.colorHex = colorHex
    }
}
