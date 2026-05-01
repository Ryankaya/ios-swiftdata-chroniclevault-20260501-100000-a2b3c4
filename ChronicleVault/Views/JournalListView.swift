import SwiftUI
import SwiftData

struct JournalListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \JournalEntry.date, order: .reverse) private var entries: [JournalEntry]
    @Query(sort: \Tag.name) private var allTags: [Tag]

    @StateObject private var viewModel = JournalListViewModel()
    @State private var showingEditor = false
    @State private var selectedEntry: JournalEntry?

    private var filteredEntries: [JournalEntry] {
        viewModel.filter(entries: entries)
    }

    var body: some View {
        NavigationStack {
            Group {
                if entries.isEmpty {
                    emptyState
                } else if filteredEntries.isEmpty {
                    noResultsState
                } else {
                    entryList
                }
            }
            .navigationTitle("Chronicle")
            .searchable(text: $viewModel.searchText, prompt: "Search entries…")
            .toolbar { toolbarContent }
            .sheet(isPresented: $showingEditor) {
                EntryEditorView()
            }
        }
    }

    // MARK: - Entry List

    private var entryList: some View {
        List {
            filterChipsSection
            ForEach(filteredEntries) { entry in
                NavigationLink(destination: EntryDetailView(entry: entry)) {
                    EntryRowView(entry: entry)
                }
                .swipeActions(edge: .trailing) {
                    Button(role: .destructive) {
                        delete(entry: entry)
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
                .swipeActions(edge: .leading) {
                    Button {
                        toggleFavorite(entry: entry)
                    } label: {
                        Label(entry.isFavorite ? "Unfavorite" : "Favorite",
                              systemImage: entry.isFavorite ? "star.slash" : "star.fill")
                    }
                    .tint(.yellow)
                }
            }
        }
        .listStyle(.plain)
        .animation(.default, value: filteredEntries.count)
    }

    @ViewBuilder
    private var filterChipsSection: some View {
        if viewModel.hasActiveFilters || !allTags.isEmpty {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    if viewModel.hasActiveFilters {
                        Button {
                            viewModel.clearFilters()
                        } label: {
                            Label("Clear", systemImage: "xmark")
                                .font(.caption)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(.red.opacity(0.12))
                                .foregroundStyle(.red)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }

                    FilterChip(
                        title: "Favorites",
                        isOn: viewModel.showFavoritesOnly,
                        icon: "star.fill"
                    ) { viewModel.showFavoritesOnly.toggle() }

                    ForEach(Mood.allCases) { mood in
                        FilterChip(
                            title: mood.emoji + " " + mood.displayName,
                            isOn: viewModel.selectedMood == mood,
                            color: mood.color
                        ) {
                            viewModel.selectedMood = viewModel.selectedMood == mood ? nil : mood
                        }
                    }

                    ForEach(allTags) { tag in
                        FilterChip(
                            title: tag.name,
                            isOn: viewModel.selectedTag?.id == tag.id,
                            color: Color(hex: tag.colorHex)
                        ) {
                            viewModel.selectedTag = viewModel.selectedTag?.id == tag.id ? nil : tag
                        }
                    }
                }
                .padding(.horizontal, 4)
                .padding(.vertical, 6)
            }
            .listRowInsets(EdgeInsets(top: 0, leading: 12, bottom: 0, trailing: 12))
            .listRowSeparator(.hidden)
        }
    }

    // MARK: - Empty / No Results States

    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "book.closed")
                .font(.system(size: 64))
                .foregroundStyle(.tertiary)
            Text("Your Chronicle Awaits")
                .font(.title2.bold())
            Text("Capture your thoughts, moods, and moments.\nEvery entry is a chapter of your story.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Button("Write First Entry") { showingEditor = true }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var noResultsState: some View {
        VStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 40))
                .foregroundStyle(.tertiary)
            Text("No entries found")
                .font(.headline)
            Text("Try adjusting your filters or search term.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Button("Clear Filters") { viewModel.clearFilters() }
                .buttonStyle(.bordered)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .navigationBarTrailing) {
            Button {
                showingEditor = true
            } label: {
                Image(systemName: "square.and.pencil")
                    .fontWeight(.semibold)
            }
        }

        ToolbarItem(placement: .navigationBarLeading) {
            Menu {
                Picker("Sort", selection: $viewModel.sortOption) {
                    ForEach(JournalListViewModel.SortOption.allCases) { opt in
                        Text(opt.rawValue).tag(opt)
                    }
                }
            } label: {
                Image(systemName: "arrow.up.arrow.down")
            }
        }
    }

    // MARK: - Actions

    private func delete(entry: JournalEntry) {
        modelContext.delete(entry)
        try? modelContext.save()
    }

    private func toggleFavorite(entry: JournalEntry) {
        entry.isFavorite.toggle()
        try? modelContext.save()
    }
}

struct FilterChip: View {
    let title: String
    let isOn: Bool
    var icon: String? = nil
    var color: Color = .accentColor
    let toggle: () -> Void

    var body: some View {
        Button(action: toggle) {
            HStack(spacing: 4) {
                if let icon {
                    Image(systemName: icon)
                        .font(.caption2)
                }
                Text(title)
                    .font(.caption)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(isOn ? color : color.opacity(0.12))
            .foregroundStyle(isOn ? .white : color)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.25), value: isOn)
    }
}
