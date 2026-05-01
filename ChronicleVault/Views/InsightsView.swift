import SwiftUI
import SwiftData

struct InsightsView: View {
    @Query private var entries: [JournalEntry]
    @StateObject private var viewModel = InsightsViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 20) {
                    moodWeatherCard
                    streakCard
                    statsGrid
                    moodRingCard
                    weeklyBarCard
                    dayOfWeekCard
                }
                .padding()
            }
            .navigationTitle("Insights")
            .onAppear { viewModel.compute(from: entries) }
            .onChange(of: entries.count) { viewModel.compute(from: entries) }
        }
    }

    // MARK: - Mood Weather

    private var moodWeatherCard: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Today's Mood Climate")
                    .font(.headline)
                    .foregroundStyle(.white)
                Spacer()
                Text(viewModel.dominantMood.emoji)
                    .font(.title)
            }
            Text(weatherDescription)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.85))
                .frame(maxWidth: .infinity, alignment: .leading)
            ProgressView(value: viewModel.averageMoodScore)
                .tint(.white)
                .background(.white.opacity(0.3))
                .clipShape(Capsule())
        }
        .padding()
        .background(
            LinearGradient(
                colors: viewModel.dominantMood.skyColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var weatherDescription: String {
        let score = viewModel.averageMoodScore
        switch score {
        case 0.80...: return "Clear skies — your journal radiates positivity! ☀️"
        case 0.60...: return "Mostly sunny with a warm breeze of gratitude 🌤"
        case 0.40...: return "Partly cloudy — a balanced emotional landscape ⛅"
        case 0.20...: return "Overcast skies — you're carrying some weight right now 🌧"
        default: return "Stormy weather — be gentle with yourself 🌩"
        }
    }

    // MARK: - Streak Card

    private var streakCard: some View {
        HStack(spacing: 0) {
            streakBadge(value: viewModel.currentStreak, label: "Current Streak", icon: "flame.fill", color: .orange)
            Divider().frame(height: 60)
            streakBadge(value: viewModel.longestStreak, label: "Longest Streak", icon: "trophy.fill", color: .yellow)
            Divider().frame(height: 60)
            streakBadge(value: viewModel.entriesThisWeek, label: "This Week", icon: "calendar.badge.checkmark", color: .blue)
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
    }

    private func streakBadge(value: Int, label: String, icon: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .font(.title2)
            Text("\(value)")
                .font(.title.bold())
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Stats Grid

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            StatTile(value: "\(viewModel.totalEntries)", label: "Total Entries", icon: "book.fill", color: .indigo)
            StatTile(value: "\(viewModel.totalWords)", label: "Words Written", icon: "pencil.line", color: .teal)
            StatTile(value: String(format: "%.0f", viewModel.averageWordsPerEntry), label: "Avg Words/Entry", icon: "text.word.spacing", color: .mint)
            StatTile(value: "\(viewModel.entriesThisMonth)", label: "This Month", icon: "calendar", color: .purple)
        }
    }

    // MARK: - Mood Ring

    private var moodRingCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Mood Distribution")
                .font(.headline)

            HStack(alignment: .center, spacing: 24) {
                Canvas { context, size in
                    drawMoodRing(context: context, size: size)
                }
                .frame(width: 130, height: 130)

                VStack(alignment: .leading, spacing: 6) {
                    ForEach(viewModel.moodStats.filter { $0.count > 0 }) { stat in
                        HStack(spacing: 6) {
                            Circle()
                                .fill(stat.mood.color)
                                .frame(width: 8, height: 8)
                            Text(stat.mood.emoji + " " + stat.mood.displayName)
                                .font(.caption)
                            Spacer()
                            Text("\(Int(stat.percentage * 100))%")
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
    }

    private func drawMoodRing(context: GraphicsContext, size: CGSize) {
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        let radius = min(size.width, size.height) / 2 - 8
        let lineWidth: CGFloat = 22
        var startAngle = Angle(degrees: -90)

        for stat in viewModel.moodStats where stat.count > 0 {
            let sweep = Angle(degrees: stat.percentage * 360)
            let path = Path { p in
                p.addArc(center: center, radius: radius,
                         startAngle: startAngle, endAngle: startAngle + sweep,
                         clockwise: false)
            }
            context.stroke(path, with: .color(stat.mood.color),
                           style: StrokeStyle(lineWidth: lineWidth, lineCap: .butt))
            startAngle += sweep + Angle(degrees: 1)
        }

        if viewModel.moodStats.allSatisfy({ $0.count == 0 }) {
            let full = Path { p in
                p.addArc(center: center, radius: radius,
                         startAngle: .degrees(-90), endAngle: .degrees(270),
                         clockwise: false)
            }
            context.stroke(full, with: .color(.secondary.opacity(0.2)),
                           style: StrokeStyle(lineWidth: lineWidth))
        }

        var text = context.resolve(Text(viewModel.dominantMood.emoji)
            .font(.system(size: 28)))
        context.draw(text, at: center)
    }

    // MARK: - Weekly Bar Chart

    private var weeklyBarCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Entries per Week")
                .font(.headline)

            if viewModel.weekBuckets.isEmpty {
                Text("Start journaling to see weekly trends")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                let maxCount = max(1, viewModel.weekBuckets.map(\.count).max() ?? 1)
                HStack(alignment: .bottom, spacing: 8) {
                    ForEach(viewModel.weekBuckets) { bucket in
                        VStack(spacing: 4) {
                            Text("\(bucket.count)")
                                .font(.system(size: 9).monospacedDigit())
                                .foregroundStyle(.secondary)
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.accentColor.gradient)
                                .frame(
                                    height: max(6, CGFloat(bucket.count) / CGFloat(maxCount) * 80)
                                )
                            Text(bucket.weekLabel)
                                .font(.system(size: 9))
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .frame(height: 110)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
    }

    // MARK: - Day of Week Chart

    private var dayOfWeekCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Most Active Days")
                .font(.headline)

            let maxCount = max(1, viewModel.dayStats.map(\.count).max() ?? 1)
            HStack(alignment: .bottom, spacing: 6) {
                ForEach(viewModel.dayStats) { day in
                    let isMax = day.count == viewModel.dayStats.map(\.count).max()
                    VStack(spacing: 4) {
                        Text("\(day.count)")
                            .font(.system(size: 9).monospacedDigit())
                            .foregroundStyle(.secondary)
                        RoundedRectangle(cornerRadius: 4)
                            .fill(isMax ? Color.orange.gradient : Color.secondary.opacity(0.25).gradient)
                            .frame(height: max(6, CGFloat(day.count) / CGFloat(maxCount) * 70))
                        Text(day.shortName)
                            .font(.system(size: 9))
                            .foregroundStyle(isMax ? .primary : .secondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 100)
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
    }
}

struct StatTile: View {
    let value: String
    let label: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(color)
                    .font(.headline)
                Spacer()
            }
            Text(value)
                .font(.title2.bold())
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(color.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
