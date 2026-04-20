import SwiftData
import SwiftUI

private enum EditorDestination: Identifiable {
    case create
    case edit(KeepNote)

    var id: String {
        switch self {
        case .create:
            return "create"
        case .edit(let note):
            return note.id.uuidString
        }
    }
}

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \KeepNote.updatedAt, order: .reverse) private var allNotes: [KeepNote]

    @State private var editorDestination: EditorDestination?
    @State private var searchText = ""
    @State private var selectedScope: NotesScope = .notes
    @State private var hasSeeded = false

    private var filteredNotes: [KeepNote] {
        let visibleNotes = allNotes.filter { note in
            selectedScope == .archive ? note.isArchived : !note.isArchived
        }

        let query = searchText.trimmed.lowercased()
        guard !query.isEmpty else {
            return visibleNotes.sorted(by: sortNotes)
        }

        return visibleNotes.filter { note in
            note.trimmedTitle.lowercased().contains(query) ||
            note.trimmedContent.lowercased().contains(query) ||
            note.nonEmptyChecklistItems.contains { $0.text.trimmed.lowercased().contains(query) }
        }
        .sorted(by: sortNotes)
    }

    private var pinnedNotes: [KeepNote] {
        filteredNotes.filter(\.isPinned)
    }

    private var otherNotes: [KeepNote] {
        filteredNotes.filter { !$0.isPinned }
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                backgroundView

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        scopePicker

                        if filteredNotes.isEmpty {
                            emptyState
                        } else {
                            if !pinnedNotes.isEmpty {
                                noteSection(title: "Pinned", subtitle: "En onemli notlar hep yakininda.", notes: pinnedNotes)
                            }

                            if !otherNotes.isEmpty {
                                noteSection(
                                    title: pinnedNotes.isEmpty ? "Tum Notlar" : "Digerleri",
                                    subtitle: pinnedNotes.isEmpty ? "Tum fikirlerin tek akista." : "Geri kalan notlarin asimetrik akisi.",
                                    notes: otherNotes
                                )
                            }
                        }

                        compactHeroSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 108)
                }

                composeButton
            }
            .navigationTitle("Black Keep")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Baslik, icerik veya checklist ara")
            .preferredColorScheme(.dark)
            .task {
                guard !hasSeeded else { return }
                hasSeeded = true
                try? NotesDataBootstrap.seedIfNeeded(in: modelContext)
            }
        }
        .sheet(item: $editorDestination) { destination in
            NoteEditorView(note: destinationNote(for: destination))
                .presentationDetents([.large])
        }
    }

    private var backgroundView: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color.black,
                    Color(red: 0.04, green: 0.05, blue: 0.07),
                    Color(red: 0.07, green: 0.08, blue: 0.11)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Circle()
                .fill(Color(red: 0.24, green: 0.38, blue: 0.63).opacity(0.18))
                .frame(width: 300, height: 300)
                .blur(radius: 28)
                .offset(x: 140, y: -280)

            Circle()
                .fill(Color(red: 0.42, green: 0.16, blue: 0.24).opacity(0.20))
                .frame(width: 240, height: 240)
                .blur(radius: 22)
                .offset(x: -160, y: 300)
        }
    }

    private var compactHeroSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Fikirlerini karanligin icinde parlak kartlara donustur.")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            Text("SwiftData ile kalici, aramasi hizli ve masonry akisi daha derli toplu bir not alani.")
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.72))
                .lineLimit(2)

            HStack(spacing: 12) {
                statCard(title: "Aktif", value: "\(allNotes.filter { !$0.isArchived }.count)", accent: Color(red: 0.40, green: 0.84, blue: 0.95))
                statCard(title: "Pinned", value: "\(allNotes.filter(\.isPinned).count)", accent: Color(red: 0.95, green: 0.72, blue: 0.41))
                statCard(title: "Arsiv", value: "\(allNotes.filter(\.isArchived).count)", accent: Color(red: 0.47, green: 0.89, blue: 0.67))
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.white.opacity(0.08))
                .background(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(.ultraThinMaterial.opacity(0.35))
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(Color.white.opacity(0.10), lineWidth: 1)
        )
    }

    private var scopePicker: some View {
        Picker("Kapsam", selection: $selectedScope) {
            ForEach(NotesScope.allCases) { scope in
                Text(scope.title).tag(scope)
            }
        }
        .pickerStyle(.segmented)
        .colorScheme(.dark)
    }

    private func noteSection(title: String, subtitle: String, notes: [KeepNote]) -> some View {
        let distribution = NoteColumnDistribution(notes: notes)

        return VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.title3.bold())
                    .foregroundStyle(.white)

                Text(subtitle)
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.55))
            }

            HStack(alignment: .top, spacing: 14) {
                noteColumn(distribution.leading)
                noteColumn(distribution.trailing)
            }
        }
    }

    private func noteColumn(_ notes: [KeepNote]) -> some View {
        LazyVStack(spacing: 14) {
            ForEach(notes) { note in
                Button {
                    editorDestination = .edit(note)
                } label: {
                    NoteCardView(note: note)
                }
                .buttonStyle(.plain)
                .contextMenu {
                    Button {
                        togglePin(for: note)
                    } label: {
                        Label(note.isPinned ? "Sabitlemeyi Kaldir" : "Sabitle", systemImage: note.isPinned ? "pin.slash" : "pin")
                    }

                    Button {
                        toggleArchive(for: note)
                    } label: {
                        Label(note.isArchived ? "Arsivden Cikar" : "Arsive Tasi", systemImage: "archivebox")
                    }

                    Button(role: .destructive) {
                        delete(note)
                    } label: {
                        Label("Sil", systemImage: "trash")
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .top)
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: selectedScope == .archive ? "archivebox" : "square.grid.2x2")
                .font(.system(size: 38, weight: .medium))
                .foregroundStyle(.white.opacity(0.8))

            Text(selectedScope == .archive ? "Arsiv su an bos" : "Henuz not eklenmedi")
                .font(.title3.bold())
                .foregroundStyle(.white)

            Text(searchText.trimmed.isEmpty ? "Sag alttaki butondan ilk notunu olustur ve koleksiyonu baslat." : "Aramana uyan bir not bulamadim.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.62))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 34)
        .padding(.horizontal, 20)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color.white.opacity(0.06))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.white.opacity(0.10), lineWidth: 1)
        )
    }

    private var composeButton: some View {
        Button {
            editorDestination = .create
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "plus")
                    .font(.headline)
                Text("Yeni Not")
                    .font(.headline.weight(.semibold))
            }
            .foregroundStyle(.black)
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(
                Capsule(style: .continuous)
                    .fill(Color.white)
            )
            .shadow(color: .black.opacity(0.35), radius: 24, x: 0, y: 12)
        }
        .padding(.trailing, 20)
        .padding(.bottom, 24)
    }

    private func statCard(title: String, value: String, accent: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Text(title)
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.62))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(accent.opacity(0.12))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(accent.opacity(0.25), lineWidth: 1)
        )
    }

    private func destinationNote(for destination: EditorDestination) -> KeepNote? {
        switch destination {
        case .create:
            return nil
        case .edit(let note):
            return note
        }
    }

    private func sortNotes(lhs: KeepNote, rhs: KeepNote) -> Bool {
        if lhs.isPinned != rhs.isPinned {
            return lhs.isPinned && !rhs.isPinned
        }

        return lhs.updatedAt > rhs.updatedAt
    }

    private func togglePin(for note: KeepNote) {
        note.isPinned.toggle()
        note.updatedAt = .now
        try? modelContext.save()
    }

    private func toggleArchive(for note: KeepNote) {
        note.isArchived.toggle()
        note.updatedAt = .now
        try? modelContext.save()
    }

    private func delete(_ note: KeepNote) {
        modelContext.delete(note)
        try? modelContext.save()
    }
}
