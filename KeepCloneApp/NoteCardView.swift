import SwiftUI
import UIKit

struct NoteCardView: View {
    let note: KeepNote

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let photoData = note.photoData, let image = UIImage(data: photoData) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 132)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }

            HStack(alignment: .top, spacing: 12) {
                Text(note.trimmedTitle.isEmpty ? "Basliksiz not" : note.trimmedTitle)
                    .font(.system(.headline, design: .rounded, weight: .bold))
                    .foregroundStyle(note.color.foreground)
                    .multilineTextAlignment(.leading)

                Spacer(minLength: 0)

                if note.isPinned {
                    Image(systemName: "pin.fill")
                        .font(.caption)
                        .foregroundStyle(note.color.accent)
                        .padding(8)
                        .background(Color.white.opacity(0.05), in: Circle())
                }
            }

            if !note.trimmedContent.isEmpty {
                Text(note.trimmedContent)
                    .font(.subheadline)
                    .foregroundStyle(note.color.foreground.opacity(0.80))
                    .lineLimit(7)
                    .multilineTextAlignment(.leading)
            }

            if !note.previewChecklistItems.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(note.previewChecklistItems) { item in
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: item.isDone ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(item.isDone ? note.color.accent : .white.opacity(0.34))
                                .font(.footnote)

                            Text(item.text.trimmed)
                                .font(.footnote)
                                .foregroundStyle(note.color.foreground.opacity(0.72))
                                .strikethrough(item.isDone, color: note.color.foreground.opacity(0.45))
                                .lineLimit(2)
                        }
                    }
                }
            }

            Divider()
                .overlay(Color.white.opacity(0.08))

            HStack {
                Label(note.updatedAt.relativeLabel, systemImage: "clock")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.48))

                Spacer()

                if note.isArchived {
                    Label("Arsiv", systemImage: "archivebox.fill")
                        .font(.caption)
                        .foregroundStyle(note.color.accent.opacity(0.88))
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            note.color.background,
                            note.color.background.opacity(0.84)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.28), radius: 20, x: 0, y: 14)
    }
}

private extension Date {
    var relativeLabel: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.unitsStyle = .short
        return formatter.localizedString(for: self, relativeTo: .now)
    }
}
