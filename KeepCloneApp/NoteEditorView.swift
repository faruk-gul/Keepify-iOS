import PhotosUI
import SwiftData
import SwiftUI
import UIKit

struct NoteEditorView: View {
    let note: KeepNote?

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var title: String
    @State private var content: String
    @State private var selectedColor: NoteColorPreset
    @State private var isPinned: Bool
    @State private var isArchived: Bool
    @State private var checklistItems: [ChecklistDraft]
    @State private var newChecklistItemText = ""
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var photoData: Data?

    init(note: KeepNote?) {
        self.note = note
        _title = State(initialValue: note?.title ?? "")
        _content = State(initialValue: note?.content ?? "")
        _selectedColor = State(initialValue: note?.color ?? .graphite)
        _isPinned = State(initialValue: note?.isPinned ?? false)
        _isArchived = State(initialValue: note?.isArchived ?? false)
        _checklistItems = State(initialValue: note?.nonEmptyChecklistItems.map {
            ChecklistDraft(id: $0.id, text: $0.text, isDone: $0.isDone, createdAt: $0.createdAt)
        } ?? [])
        _photoData = State(initialValue: note?.photoData)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    editorShell
                    colorPalette
                    settingsPanel
                }
                .padding(20)
                .padding(.bottom, 32)
            }
            .background(editorBackground.ignoresSafeArea())
            .navigationTitle(note == nil ? "Yeni Not" : "Notu Duzenle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Kapat") {
                        dismiss()
                    }
                    .tint(.white.opacity(0.88))
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Kaydet") {
                        saveNote()
                    }
                    .fontWeight(.semibold)
                    .disabled(isSaveDisabled)
                }
            }
            .preferredColorScheme(.dark)
            .task(id: selectedPhotoItem) {
                guard let selectedPhotoItem else { return }
                photoData = try? await selectedPhotoItem.loadTransferable(type: Data.self)
            }
        }
    }

    private var editorBackground: some View {
        LinearGradient(
            colors: [
                Color.black,
                Color(red: 0.06, green: 0.07, blue: 0.10),
                selectedColor.background.opacity(0.55)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var editorShell: some View {
        VStack(alignment: .leading, spacing: 18) {
            if let photoData, let image = UIImage(data: photoData) {
                ZStack(alignment: .topTrailing) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 180)
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))

                    Button(role: .destructive) {
                        self.photoData = nil
                        selectedPhotoItem = nil
                    } label: {
                        Image(systemName: "xmark")
                            .font(.caption.bold())
                            .foregroundStyle(.white)
                            .padding(10)
                            .background(Color.black.opacity(0.66), in: Circle())
                    }
                    .padding(12)
                }
            }

            TextField("Baslik", text: $title, axis: .vertical)
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Color.white.opacity(0.05))

                if content.trimmed.isEmpty {
                    Text("Fikrini yaz, liste cikart ya da ilhamini sabitle...")
                        .foregroundStyle(.white.opacity(0.34))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 18)
                }

                TextEditor(text: $content)
                    .frame(minHeight: 140)
                    .scrollContentBackground(.hidden)
                    .foregroundStyle(.white.opacity(0.9))
                    .padding(10)
            }

            checklistSection
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .fill(selectedColor.background.opacity(0.92))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }

    private var checklistSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Checklist")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white.opacity(0.56))

            ForEach($checklistItems) { $item in
                HStack(spacing: 12) {
                    Button {
                        item.isDone.toggle()
                    } label: {
                        Image(systemName: item.isDone ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(item.isDone ? selectedColor.accent : .white.opacity(0.42))
                            .font(.title3)
                    }

                    TextField("Madde", text: $item.text)
                        .foregroundStyle(.white)

                    Button(role: .destructive) {
                        checklistItems.removeAll { $0.id == item.id }
                    } label: {
                        Image(systemName: "minus.circle.fill")
                            .foregroundStyle(.red.opacity(0.9))
                    }
                }
                .padding(12)
                .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            }

            HStack(spacing: 12) {
                TextField("Yeni checklist maddesi", text: $newChecklistItemText)
                    .textFieldStyle(.plain)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                Button {
                    addChecklistItem()
                } label: {
                    Image(systemName: "plus")
                        .font(.headline)
                        .foregroundStyle(.black)
                        .frame(width: 44, height: 44)
                        .background(Color.white, in: Circle())
                }
                .disabled(newChecklistItemText.trimmed.isEmpty)
            }
        }
    }

    private var colorPalette: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Kart Rengi")
                .font(.headline)
                .foregroundStyle(.white)

            HStack(spacing: 12) {
                ForEach(NoteColorPreset.allCases) { color in
                    Button {
                        selectedColor = color
                    } label: {
                        Circle()
                            .fill(color.background)
                            .frame(width: 38, height: 38)
                            .overlay(
                                Circle()
                                    .stroke(color.accent.opacity(selectedColor == color ? 1 : 0.28), lineWidth: 2)
                            )
                            .overlay {
                                if selectedColor == color {
                                    Image(systemName: "checkmark")
                                        .font(.caption.bold())
                                        .foregroundStyle(color.accent)
                                }
                            }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(18)
        .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }

    private var settingsPanel: some View {
        VStack(alignment: .leading, spacing: 16) {
            Toggle("Sabitle", isOn: $isPinned)
                .tint(selectedColor.accent)

            Toggle("Arsive tasi", isOn: $isArchived)
                .tint(selectedColor.accent)

            PhotosPicker(selection: $selectedPhotoItem, matching: .images, photoLibrary: .shared()) {
                Label(photoData == nil ? "Galeriden Foto Ekle" : "Fotografi Degistir", systemImage: "photo.on.rectangle")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(selectedColor.accent)

            if let note {
                Button(role: .destructive) {
                    modelContext.delete(note)
                    try? modelContext.save()
                    dismiss()
                } label: {
                    Label("Notu Sil", systemImage: "trash")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
        }
        .foregroundStyle(.white)
        .padding(18)
        .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }

    private var isSaveDisabled: Bool {
        title.trimmed.isEmpty &&
        content.trimmed.isEmpty &&
        checklistItems.allSatisfy { $0.text.trimmed.isEmpty } &&
        photoData == nil
    }

    private func addChecklistItem() {
        let value = newChecklistItemText.trimmed
        guard !value.isEmpty else { return }

        checklistItems.append(ChecklistDraft(text: value))
        newChecklistItemText = ""
    }

    private func saveNote() {
        let activeItems = checklistItems.filter { !$0.text.trimmed.isEmpty }

        if let note {
            note.title = title.trimmed
            note.content = content.trimmed
            note.isPinned = isPinned
            note.isArchived = isArchived
            note.color = selectedColor
            note.photoData = photoData
            note.updatedAt = .now
            note.checklistItems.removeAll()
            note.checklistItems = activeItems.map {
                ChecklistEntry(id: $0.id, text: $0.text.trimmed, isDone: $0.isDone, createdAt: $0.createdAt)
            }
        } else {
            let newNote = KeepNote(
                title: title.trimmed,
                content: content.trimmed,
                createdAt: .now,
                updatedAt: .now,
                isPinned: isPinned,
                isArchived: isArchived,
                color: selectedColor,
                photoData: photoData,
                checklistItems: activeItems.map {
                    ChecklistEntry(id: $0.id, text: $0.text.trimmed, isDone: $0.isDone, createdAt: $0.createdAt)
                }
            )
            modelContext.insert(newNote)
        }

        try? modelContext.save()
        dismiss()
    }
}

private struct ChecklistDraft: Identifiable {
    var id: UUID = UUID()
    var text: String
    var isDone: Bool = false
    var createdAt: Date = .now
}
