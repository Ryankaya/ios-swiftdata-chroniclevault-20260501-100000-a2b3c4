import SwiftUI
import SwiftData

struct TagManagerView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Tag.name) private var tags: [Tag]

    @State private var showingAddTag = false
    @State private var tagToDelete: Tag?
    @State private var showingDeleteAlert = false

    var body: some View {
        NavigationStack {
            Group {
                if tags.isEmpty {
                    emptyState
                } else {
                    tagList
                }
            }
            .navigationTitle("Tags")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddTag = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddTag) {
                AddTagSheet()
            }
            .alert("Delete Tag?", isPresented: $showingDeleteAlert) {
                Button("Delete", role: .destructive) {
                    if let tag = tagToDelete {
                        modelContext.delete(tag)
                        try? modelContext.save()
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("The tag will be removed from all entries.")
            }
        }
    }

    private var tagList: some View {
        List {
            ForEach(tags) { tag in
                HStack(spacing: 12) {
                    Circle()
                        .fill(Color(hex: tag.colorHex))
                        .frame(width: 14, height: 14)
                    Text(tag.name)
                        .font(.body)
                    Spacer()
                    Text("\(tag.entries.count) entries")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .swipeActions {
                    Button(role: .destructive) {
                        tagToDelete = tag
                        showingDeleteAlert = true
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "tag.slash")
                .font(.system(size: 48))
                .foregroundStyle(.tertiary)
            Text("No Tags Yet")
                .font(.headline)
            Text("Create tags to organize your journal entries by topic or theme.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Button("Create First Tag") { showingAddTag = true }
                .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct AddTagSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var name: String = ""
    @State private var selectedColor: String = "#007AFF"

    private let presetColors = [
        "#007AFF", "#FF3B30", "#FF9500", "#FFCC00", "#34C759",
        "#00C7BE", "#30B0C7", "#32ADE6", "#5856D6", "#AF52DE",
        "#FF2D55", "#A2845E"
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section("Tag Name") {
                    TextField("e.g. Work, Personal, Ideas", text: $name)
                }
                Section("Color") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 12) {
                        ForEach(presetColors, id: \.self) { hex in
                            Circle()
                                .fill(Color(hex: hex))
                                .frame(width: 36, height: 36)
                                .overlay(
                                    Circle().stroke(.white, lineWidth: selectedColor == hex ? 3 : 0)
                                        .shadow(radius: selectedColor == hex ? 2 : 0)
                                )
                                .scaleEffect(selectedColor == hex ? 1.1 : 1.0)
                                .onTapGesture { selectedColor = hex }
                                .animation(.spring(response: 0.25), value: selectedColor)
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("Preview") {
                    Text(name.isEmpty ? "Tag Name" : name)
                        .font(.caption)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color(hex: selectedColor).opacity(0.2))
                        .foregroundStyle(Color(hex: selectedColor))
                        .clipShape(Capsule())
                }
            }
            .navigationTitle("New Tag")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let tag = Tag(name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                                      colorHex: selectedColor)
                        modelContext.insert(tag)
                        try? modelContext.save()
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .bold()
                }
            }
        }
    }
}
