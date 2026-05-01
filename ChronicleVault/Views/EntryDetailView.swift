import SwiftUI
import SwiftData

struct EntryDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var allTags: [Tag]

    let entry: JournalEntry

    @State private var showingEditor = false
    @State private var showingDeleteAlert = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                moodWeatherHeader
                metaRow
                if !entry.tags.isEmpty { tagRow }
                Divider()
                contentSection
                Spacer(minLength: 40)
            }
            .padding()
        }
        .navigationTitle(entry.title.isEmpty ? "Entry" : entry.title)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                Button {
                    toggleFavorite()
                } label: {
                    Image(systemName: entry.isFavorite ? "star.fill" : "star")
                        .foregroundStyle(entry.isFavorite ? .yellow : .secondary)
                }

                Button("Edit") { showingEditor = true }

                Button(role: .destructive) {
                    showingDeleteAlert = true
                } label: {
                    Image(systemName: "trash")
                }
            }
        }
        .alert("Delete Entry?", isPresented: $showingDeleteAlert) {
            Button("Delete", role: .destructive) { deleteEntry() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This action cannot be undone.")
        }
        .sheet(isPresented: $showingEditor) {
            EntryEditorView(existingEntry: entry)
        }
    }

    private var moodWeatherHeader: some View {
        ZStack {
            LinearGradient(
                colors: entry.mood.skyColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .frame(maxWidth: .infinity)
            .frame(height: 120)
            .clipShape(RoundedRectangle(cornerRadius: 16))

            VStack(spacing: 4) {
                Text(entry.mood.emoji)
                    .font(.system(size: 48))
                Text(entry.mood.displayName)
                    .font(.headline)
                    .foregroundStyle(.white)
                    .shadow(radius: 2)
            }
        }
    }

    private var metaRow: some View {
        HStack(spacing: 16) {
            Label(entry.formattedDate, systemImage: "calendar")
            Spacer()
            Label("\(entry.wordCount) words", systemImage: "text.alignleft")
            Label("\(entry.readingTime) min read", systemImage: "clock")
        }
        .font(.caption)
        .foregroundStyle(.secondary)
    }

    private var tagRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(entry.tags) { tag in
                    Text(tag.name)
                        .font(.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color(hex: tag.colorHex).opacity(0.2))
                        .foregroundStyle(Color(hex: tag.colorHex))
                        .clipShape(Capsule())
                }
            }
        }
    }

    private var contentSection: some View {
        Group {
            if entry.content.isEmpty {
                Text("No content written for this entry.")
                    .foregroundStyle(.tertiary)
                    .italic()
            } else {
                Text(entry.content)
                    .font(.body)
                    .lineSpacing(6)
            }
        }
    }

    private func toggleFavorite() {
        entry.isFavorite.toggle()
        try? modelContext.save()
    }

    private func deleteEntry() {
        modelContext.delete(entry)
        try? modelContext.save()
        dismiss()
    }
}
