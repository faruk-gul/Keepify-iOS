import Foundation
import SwiftData
import SwiftUI

enum NotesDataBootstrap {
    static func seedIfNeeded(in context: ModelContext) throws {
        let descriptor = FetchDescriptor<KeepNote>()
        let existingCount = try context.fetchCount(descriptor)

        guard existingCount == 0 else { return }

        for (index, seed) in KeepNote.sampleBlueprints.enumerated() {
            let createdAt = Date.now.addingTimeInterval(TimeInterval(-(index + 1) * 7_200))
            let note = KeepNote(
                title: seed.title,
                content: seed.content,
                createdAt: createdAt,
                updatedAt: createdAt.addingTimeInterval(1_200),
                isPinned: seed.isPinned,
                isArchived: seed.isArchived,
                color: seed.color,
                checklistItems: seed.checklistItems.enumerated().map { itemIndex, item in
                    ChecklistEntry(
                        text: item.text,
                        isDone: item.isDone,
                        createdAt: createdAt.addingTimeInterval(TimeInterval(itemIndex))
                    )
                }
            )
            context.insert(note)
        }

        try context.save()
    }
}

struct NoteColumnDistribution {
    let leading: [KeepNote]
    let trailing: [KeepNote]

    init(notes: [KeepNote]) {
        var leadingColumn: [KeepNote] = []
        var trailingColumn: [KeepNote] = []
        var leadingHeight: CGFloat = 0
        var trailingHeight: CGFloat = 0

        for note in notes {
            if leadingHeight <= trailingHeight {
                leadingColumn.append(note)
                leadingHeight += note.estimatedCardHeight
            } else {
                trailingColumn.append(note)
                trailingHeight += note.estimatedCardHeight
            }
        }

        leading = leadingColumn
        trailing = trailingColumn
    }
}
