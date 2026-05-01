# ChronicleVault

A production-level SwiftUI iOS app demonstrating **SwiftData** — Apple's modern persistence framework introduced in iOS 17. ChronicleVault is a smart personal journal with mood tracking, tag organization, writing analytics, and a "Mood Weather" system that visualizes emotional patterns across your entries.

## Feature: SwiftData

SwiftData replaces Core Data with a Swift-native, macro-driven API. This app showcases:

- **`@Model` macro** — declarative model definitions with automatic persistence
- **`@Attribute(.unique)`** — unique constraints enforced by the persistent store
- **`@Relationship` with inverse** — many-to-many (entries ↔ tags) and cascade delete rules
- **`@Query` macro** — reactive data fetching with sort descriptors directly in SwiftUI views
- **`ModelContainer` & `ModelConfiguration`** — explicit schema and store configuration at app launch
- **`ModelContext`** — CRUD operations (insert, delete, save) accessed via SwiftUI Environment
- **`Schema`** — explicit schema declaration for future migration support

## Architecture: MVVM

```
Models/
  JournalEntry.swift     — @Model: title, content, mood, date, isFavorite, wordCount
  Tag.swift              — @Model: name, colorHex + many-to-many relationship
  Mood.swift             — Enum with emoji, color, score, sky-gradient properties

ViewModels/
  JournalListViewModel   — filter/sort state; pure filter(entries:) function
  EntryEditorViewModel   — editing state; saveNew/update methods
  InsightsViewModel      — streak calculation, mood/day/week statistics

Views/
  JournalListView        — @Query fetch + filter chips + sort menu + swipe actions
  EntryDetailView        — mood weather card + tag pills + full content display
  EntryEditorView        — mood picker chips + FlowTagSelector + live word count
  InsightsView           — Canvas mood ring + bar charts + streak badges
  TagManagerView         — full tag CRUD with color picker
```

## Key SwiftData Patterns

```swift
// @Model declaration
@Model
final class JournalEntry {
    @Attribute(.unique) var id: UUID
    var title: String
    @Relationship(deleteRule: .nullify)
    var tags: [Tag] = []
}

// @Query in a SwiftUI view
@Query(sort: \JournalEntry.date, order: .reverse) private var entries: [JournalEntry]

// ModelContainer with explicit Schema
let schema = Schema([JournalEntry.self, Tag.self])
let container = try ModelContainer(for: schema, configurations: [ModelConfiguration(schema: schema)])

// CRUD via ModelContext
context.insert(newEntry)
context.delete(entry)
try? context.save()
```

## Creative Feature: Mood Weather

The Insights tab displays a **Mood Climate** card — a gradient sky whose colors dynamically reflect the weighted average of all your journal moods. Clear golden skies signal positivity, while blue-indigo tones reflect introspective entries. The ring chart (Canvas-drawn) shows mood distribution, and streak badges gamify consistent journaling.

## Apple Documentation

- [SwiftData Overview](https://developer.apple.com/documentation/swiftdata)
- [Preserving your app's model data across launches (SwiftData tutorial)](https://developer.apple.com/documentation/swiftdata/preserving-your-apps-model-data-across-launches)
- [@Model macro reference](https://developer.apple.com/documentation/swiftdata/model())
- [@Query macro reference](https://developer.apple.com/documentation/swiftdata/query(_:animation:))
- [ModelContainer](https://developer.apple.com/documentation/swiftdata/modelcontainer)
- [Defining data relationships with enumerations and model classes](https://developer.apple.com/documentation/swiftdata/defining-data-relationships-with-enumerations-and-model-classes)

## Requirements

- iOS 17.0+
- Xcode 15+
- Swift 5.9+

## Build

1. Open `ChronicleVault.xcodeproj`
2. Select a simulator or device (iOS 17+)
3. Build & Run (⌘R)
