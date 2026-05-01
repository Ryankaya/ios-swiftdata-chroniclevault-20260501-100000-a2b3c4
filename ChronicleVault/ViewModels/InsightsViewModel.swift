import Foundation
import SwiftUI

@MainActor
final class InsightsViewModel: ObservableObject {
    struct MoodStat: Identifiable {
        let id = UUID()
        let mood: Mood
        let count: Int
        let percentage: Double
    }

    struct DayStat: Identifiable {
        let id = UUID()
        let shortName: String
        let count: Int
        let weekday: Int
    }

    struct WeekBucket: Identifiable {
        let id = UUID()
        let weekLabel: String
        let count: Int
    }

    @Published var totalEntries: Int = 0
    @Published var totalWords: Int = 0
    @Published var currentStreak: Int = 0
    @Published var longestStreak: Int = 0
    @Published var averageWordsPerEntry: Double = 0
    @Published var averageMoodScore: Double = 0.5
    @Published var dominantMood: Mood = .neutral
    @Published var moodStats: [MoodStat] = []
    @Published var dayStats: [DayStat] = []
    @Published var weekBuckets: [WeekBucket] = []
    @Published var entriesThisWeek: Int = 0
    @Published var entriesThisMonth: Int = 0

    func compute(from entries: [JournalEntry]) {
        guard !entries.isEmpty else {
            reset()
            return
        }

        totalEntries = entries.count
        totalWords = entries.reduce(0) { $0 + $1.wordCount }
        averageWordsPerEntry = Double(totalWords) / Double(totalEntries)
        averageMoodScore = entries.reduce(0.0) { $0 + $1.mood.score } / Double(totalEntries)

        computeMoodStats(entries: entries)
        computeDayStats(entries: entries)
        computeStreaks(entries: entries)
        computePeriodCounts(entries: entries)
        computeWeekBuckets(entries: entries)

        dominantMood = moodStats.first?.mood ?? .neutral
    }

    private func reset() {
        totalEntries = 0; totalWords = 0; currentStreak = 0
        longestStreak = 0; averageWordsPerEntry = 0; averageMoodScore = 0.5
        moodStats = []; dayStats = []; weekBuckets = []
        entriesThisWeek = 0; entriesThisMonth = 0; dominantMood = .neutral
    }

    private func computeMoodStats(entries: [JournalEntry]) {
        var counts: [Mood: Int] = Dictionary(uniqueKeysWithValues: Mood.allCases.map { ($0, 0) })
        entries.forEach { counts[$0.mood, default: 0] += 1 }
        moodStats = counts.map { mood, count in
            MoodStat(mood: mood, count: count,
                     percentage: Double(count) / Double(entries.count))
        }.sorted { $0.count > $1.count }
    }

    private func computeDayStats(entries: [JournalEntry]) {
        let calendar = Calendar.current
        var counts = [Int: Int]()
        entries.forEach {
            let w = calendar.component(.weekday, from: $0.date)
            counts[w, default: 0] += 1
        }
        let names = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
        dayStats = (1...7).map { day in
            DayStat(shortName: names[day - 1], count: counts[day] ?? 0, weekday: day)
        }
    }

    private func computeStreaks(entries: [JournalEntry]) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let uniqueDays = Array(Set(entries.map { calendar.startOfDay(for: $0.date) }))
            .sorted(by: >)

        guard let mostRecent = uniqueDays.first else { return }

        let daysSinceLastEntry = calendar.dateComponents([.day], from: mostRecent, to: today).day ?? 0
        guard daysSinceLastEntry <= 1 else {
            currentStreak = 0
            longestStreak = computeLongestStreak(days: uniqueDays)
            return
        }

        var streak = 1
        var maxStreak = 1
        var current = 1

        for i in 0..<(uniqueDays.count - 1) {
            let diff = calendar.dateComponents([.day], from: uniqueDays[i + 1], to: uniqueDays[i]).day ?? 0
            if diff == 1 {
                streak += 1
                maxStreak = max(maxStreak, streak)
                if i == uniqueDays.count - 2 || !isConsecutive(uniqueDays[i + 1], uniqueDays[i + 2], calendar) {
                    current = streak
                }
            } else {
                if current == 1 { current = streak }
                streak = 1
            }
        }

        currentStreak = current == 1 ? streak : current
        longestStreak = maxStreak
    }

    private func isConsecutive(_ a: Date, _ b: Date, _ cal: Calendar) -> Bool {
        (cal.dateComponents([.day], from: a, to: b).day ?? 0) == 1
    }

    private func computeLongestStreak(days: [Date]) -> Int {
        guard !days.isEmpty else { return 0 }
        let calendar = Calendar.current
        var max = 1, streak = 1
        for i in 0..<(days.count - 1) {
            let diff = calendar.dateComponents([.day], from: days[i + 1], to: days[i]).day ?? 0
            streak = diff == 1 ? streak + 1 : 1
            max = Swift.max(max, streak)
        }
        return max
    }

    private func computePeriodCounts(entries: [JournalEntry]) {
        let calendar = Calendar.current
        let now = Date()
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: now)!
        let monthAgo = calendar.date(byAdding: .month, value: -1, to: now)!
        entriesThisWeek = entries.filter { $0.date >= weekAgo }.count
        entriesThisMonth = entries.filter { $0.date >= monthAgo }.count
    }

    private func computeWeekBuckets(entries: [JournalEntry]) {
        let calendar = Calendar.current
        var buckets = [Int: Int]()
        for entry in entries {
            let week = calendar.component(.weekOfYear, from: entry.date)
            let year = calendar.component(.year, from: entry.date)
            let key = year * 100 + week
            buckets[key, default: 0] += 1
        }
        weekBuckets = buckets.sorted { $0.key < $1.key }.suffix(8).map { key, count in
            let w = key % 100
            WeekBucket(weekLabel: "W\(w)", count: count)
        }
    }
}
