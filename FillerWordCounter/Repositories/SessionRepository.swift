import Foundation
import SwiftData

@MainActor
final class SessionRepository {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func createSession(startedAt: Date = Date(), localeIdentifier: String) -> Session {
        let session = Session(startedAt: startedAt)
        session.localeIdentifier = localeIdentifier
        session.createdAt = Date()
        session.updatedAt = Date()
        modelContext.insert(session)
        return session
    }

    func finalizeSession(
        session: Session,
        endedAt: Date,
        activeDurationSeconds: Double,
        metrics: SessionMetrics,
        topFillerName: String?
    ) {
        session.endedAt = endedAt
        session.durationSeconds = activeDurationSeconds
        session.totalFillers = metrics.totalFillers
        session.fillerPerMinute = metrics.fillerPerMinute
        session.topFillerName = topFillerName
        session.updatedAt = Date()
    }

    func fetchRecent(limit: Int) throws -> [Session] {
        var descriptor = FetchDescriptor<Session>(
            sortBy: [SortDescriptor(\Session.startedAt, order: .reverse)]
        )
        descriptor.fetchLimit = limit
        return try modelContext.fetch(descriptor)
    }

    func fetchSessions(from startDate: Date, to endDate: Date, tag: SessionTag?) throws -> [Session] {
        let descriptor = FetchDescriptor<Session>(
            predicate: #Predicate { session in
                session.startedAt >= startDate && session.startedAt <= endDate
            },
            sortBy: [SortDescriptor(\Session.startedAt, order: .reverse)]
        )
        let sessions = try modelContext.fetch(descriptor)
        guard let tag else {
            return sessions
        }
        return sessions.filter { session in
            session.tags?.contains(where: { $0.id == tag.id }) ?? false
        }
    }

    func delete(session: Session) {
        modelContext.delete(session)
    }

    func save() throws {
        if modelContext.hasChanges {
            try modelContext.save()
        }
    }
}
