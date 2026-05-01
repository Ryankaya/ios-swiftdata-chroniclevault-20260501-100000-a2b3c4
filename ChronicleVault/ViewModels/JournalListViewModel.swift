import SwiftUI
import Combine

@MainActor
final class JournalListViewModel: ObservableObject {
    enum SortOption: String, CaseIterable, Identifiable {
        case newest = "Newest First"
        case oldest = "Oldest First"
        case title = "Title A–Z"
        case wordCount = "Longest First"
        var id: String { rawValue }
    }

    @Published var searchText: String = ""
    @Published var selectedMood: Mood? = nil
    @Published var showFavoritesOnly: Bool = false
    @Published var selectedTag: Tag? = nil
    @Published var sortOption: SortOption = .newest

    var hasActiveFilters: Bool {
        selectedMood != nil || showFavoritesOnly || selectedTag != nil
    }

    func clearFilters() {
        selectedMood = nil
        showFavoritesOnly = false
        selectedTag = nil
    }

    func filter(entries: [JournalEntry]) -> [JournalEntry] {
        var result = entries

        if !searchText.isEmpty {
            result = result.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.content.localizedCaseInsensitiveContains(searchText)
            }
        }

        if let mood = selectedMood {
            result = result.filter { $0.mood == mood }
        }

        if showFavoritesOnly {
            result = result.filter { $0.isFavorite }
        }

        if let tag = selectedTag {
            result = result.filter { entry in
                entry.tags.contains(where: { $0.id == tag.id })
            }
        }

        switch sortOption {
        case .newest:
            result.sort { $0.date > $1.date }
        case .oldest:
            result.sort { $0.date < $1.date }
        case .title:
            result.sort { $0.title.localizedCompare($1.title) == .orderedAscending }
        case .wordCount:
            result.sort { $0.wordCount > $1.wordCount }
        }

        return result
    }
}
