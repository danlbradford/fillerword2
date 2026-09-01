import Foundation
import SwiftData

@MainActor
final class OccurrenceRepository {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func addOccurrences(_ occurrences: [Occurrence], to session: Session, run: Run?) {
        for occurrence in occurrences {
            occurrence.session = session
            occurrence.run = run
            modelContext.insert(occurrence)
        }
    }

    func fetchOccurrences(for session: Session) throws -> [Occurrence] {
        let sessionID = session.id
        let descriptor = FetchDescriptor<Occurrence>(
            predicate: #Predicate { occurrence in
                occurrence.session?.id == sessionID
            },
            sortBy: [SortDescriptor(\Occurrence.startOffsetSeconds, order: .forward)]
        )
        return try modelContext.fetch(descriptor)
    }

    func deleteOccurrences(for session: Session) throws {
        let occurrences = try fetchOccurrences(for: session)
        for occurrence in occurrences {
            modelContext.delete(occurrence)
        }
    }

    func save() throws {
        if modelContext.hasChanges {
            try modelContext.save()
        }
    }
}
