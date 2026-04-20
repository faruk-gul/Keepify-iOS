import Foundation
import SwiftData
import SwiftUI

enum NoteColorPreset: String, CaseIterable, Codable, Identifiable {
    case graphite
    case obsidian
    case ocean
    case emerald
    case ember
    case plum

    var id: Self { self }

    var title: String {
        switch self {
        case .graphite:
            return "Graphite"
        case .obsidian:
            return "Obsidian"
        case .ocean:
            return "Ocean"
        case .emerald:
            return "Emerald"
        case .ember:
            return "Ember"
        case .plum:
            return "Plum"
        }
    }

    var background: Color {
        switch self {
        case .graphite:
            return Color(red: 0.14, green: 0.15, blue: 0.18)
        case .obsidian:
            return Color(red: 0.09, green: 0.10, blue: 0.12)
        case .ocean:
            return Color(red: 0.08, green: 0.22, blue: 0.30)
        case .emerald:
            return Color(red: 0.06, green: 0.24, blue: 0.20)
        case .ember:
            return Color(red: 0.29, green: 0.14, blue: 0.12)
        case .plum:
            return Color(red: 0.23, green: 0.12, blue: 0.25)
        }
    }

    var accent: Color {
        switch self {
        case .graphite:
            return Color(red: 0.63, green: 0.68, blue: 0.76)
        case .obsidian:
            return Color(red: 0.85, green: 0.72, blue: 0.48)
        case .ocean:
            return Color(red: 0.39, green: 0.77, blue: 0.95)
        case .emerald:
            return Color(red: 0.44, green: 0.89, blue: 0.72)
        case .ember:
            return Color(red: 0.95, green: 0.59, blue: 0.45)
        case .plum:
            return Color(red: 0.84, green: 0.57, blue: 0.99)
        }
    }

    var foreground: Color {
        Color.white.opacity(0.94)
    }
}

enum NotesScope: String, CaseIterable, Identifiable {
    case notes
    case archive

    var id: Self { self }

    var title: String {
        switch self {
        case .notes:
            return "Notlar"
        case .archive:
            return "Arsiv"
        }
    }
}

@Model
final class ChecklistEntry {
    var id: UUID
    var text: String
    var isDone: Bool
    var createdAt: Date

    init(id: UUID = UUID(), text: String, isDone: Bool = false, createdAt: Date = .now) {
        self.id = id
        self.text = text
        self.isDone = isDone
        self.createdAt = createdAt
    }
}

@Model
final class KeepNote {
    var id: UUID
    var title: String
    var content: String
    var createdAt: Date
    var updatedAt: Date
    var isPinned: Bool
    var isArchived: Bool
    var colorRawValue: String
    var photoData: Data?

    @Relationship(deleteRule: .cascade)
    var checklistItems: [ChecklistEntry]

    init(
        id: UUID = UUID(),
        title: String = "",
        content: String = "",
        createdAt: Date = .now,
        updatedAt: Date = .now,
        isPinned: Bool = false,
        isArchived: Bool = false,
        color: NoteColorPreset = .graphite,
        photoData: Data? = nil,
        checklistItems: [ChecklistEntry] = []
    ) {
        self.id = id
        self.title = title
        self.content = content
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.isPinned = isPinned
        self.isArchived = isArchived
        self.colorRawValue = color.rawValue
        self.photoData = photoData
        self.checklistItems = checklistItems
    }

    var color: NoteColorPreset {
        get { NoteColorPreset(rawValue: colorRawValue) ?? .graphite }
        set { colorRawValue = newValue.rawValue }
    }

    var trimmedTitle: String {
        title.trimmed
    }

    var trimmedContent: String {
        content.trimmed
    }

    var nonEmptyChecklistItems: [ChecklistEntry] {
        checklistItems
            .filter { !$0.text.trimmed.isEmpty }
            .sorted { $0.createdAt < $1.createdAt }
    }

    var previewChecklistItems: [ChecklistEntry] {
        Array(nonEmptyChecklistItems.prefix(4))
    }

    var hasPhoto: Bool {
        photoData != nil
    }

    var estimatedCardHeight: CGFloat {
        let titleLines = CGFloat(max(1, Int(ceil(Double(trimmedTitle.count) / 18.0))))
        let contentLines = CGFloat(min(6, Int(ceil(Double(trimmedContent.count) / 28.0))))
        let checklistHeight = CGFloat(previewChecklistItems.count) * 28
        let photoHeight: CGFloat = hasPhoto ? 132 : 0
        return 120 + (titleLines * 18) + (contentLines * 18) + checklistHeight + photoHeight
    }

    var isEffectivelyEmpty: Bool {
        trimmedTitle.isEmpty && trimmedContent.isEmpty && nonEmptyChecklistItems.isEmpty && photoData == nil
    }
}

extension KeepNote {
    static let sampleBlueprints: [NoteSeed] = [
        NoteSeed(
            title: "Gece sprint notlari",
            content: "Masonry akisi yuksek kartlarda daha zengin gorunuyor. Hero alani sade ama premium kalmali.",
            color: .graphite,
            isPinned: true,
            checklistItems: []
        ),
        NoteSeed(
            title: "Hafta ici plan",
            content: "",
            color: .emerald,
            isPinned: false,
            checklistItems: [
                .init(text: "SwiftData CRUD"),
                .init(text: "Arama cubugu"),
                .init(text: "Foto secici", isDone: true),
                .init(text: "Pin mantigi")
            ]
        ),
        NoteSeed(
            title: "Moodboard",
            content: "Cam hissi veren paneller, yumusak blur ve koyu tonlar. Sari Keep hissi yerine daha editoral bir estetik.",
            color: .plum,
            isPinned: true,
            checklistItems: []
        ),
        NoteSeed(
            title: "Arsiv denemesi",
            content: "Bu not arsiv sekmesini ilk acilista bos birakmamak icin geliyor.",
            color: .ocean,
            isPinned: false,
            isArchived: true,
            checklistItems: []
        )
    ]
}

struct NoteSeed {
    let title: String
    let content: String
    let color: NoteColorPreset
    let isPinned: Bool
    var isArchived: Bool = false
    let checklistItems: [ChecklistSeed]
}

struct ChecklistSeed {
    let text: String
    var isDone: Bool = false
}

extension String {
    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
