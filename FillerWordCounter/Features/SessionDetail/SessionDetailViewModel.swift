import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class SessionDetailViewModel {
    let sessionID: UUID

    var session: Session?
    var summary: SessionSummary?
    var breakdown: [FillerCount] = []
    var tags: [SessionTag] = []

    var isEditing: Bool = false
    var editName: String = ""
    var editTagIDs: Set<UUID> = []
    var newTagName: String = ""

    var shareCardURL: URL?
    var pdfURL: URL?
    var exportErrorMessage: String?

    init(sessionID: UUID) {
        self.sessionID = sessionID
    }

    var navigationTitle: String {
        guard let session else {
            return "Session"
        }
        if let name = session.name, !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return name
        }
        return session.startedAt.formatted(.dateTime.month(.abbreviated).day().year().hour().minute())
    }

    var canAddTag: Bool {
        !newTagName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func load(modelContext: ModelContext) {
        do {
            let sessionDescriptor = FetchDescriptor<Session>(
                predicate: #Predicate { session in
                    session.id == sessionID
                }
            )
            session = try modelContext.fetch(sessionDescriptor).first

            let tagDescriptor = FetchDescriptor<SessionTag>(
                sortBy: [SortDescriptor(\SessionTag.name, order: .forward)]
            )
            tags = try modelContext.fetch(tagDescriptor)

            guard let session else {
                summary = nil
                breakdown = []
                clearExports()
                return
            }

            let occurrenceRepository = OccurrenceRepository(modelContext: modelContext)
            let occurrences = try occurrenceRepository.fetchOccurrences(for: session)
            breakdown = buildBreakdown(from: occurrences)

            let durationSeconds = resolveDurationSeconds(for: session)
            summary = SessionSummary(
                sessionDate: session.endedAt ?? session.startedAt,
                durationSeconds: durationSeconds,
                totalFillers: session.totalFillers,
                fillerPerMinute: session.fillerPerMinute,
                topFillers: Array(breakdown.prefix(5)),
                localeIdentifier: session.localeIdentifier,
                sessionName: session.name
            )

            updateExports()
        } catch {
            session = nil
            summary = nil
            breakdown = []
            tags = []
            clearExports()
        }
    }

    func beginEditing() {
        guard let session else {
            return
        }
        editName = session.name ?? ""
        editTagIDs = Set(session.tags?.map(\.id) ?? [])
        newTagName = ""
        isEditing = true
    }

    func cancelEditing() {
        isEditing = false
        newTagName = ""
    }

    func saveEdits(modelContext: ModelContext) {
        guard let session else {
            return
        }

        let trimmedName = editName.trimmingCharacters(in: .whitespacesAndNewlines)
        session.name = trimmedName.isEmpty ? nil : trimmedName
        session.tags = tags.filter { editTagIDs.contains($0.id) }
        session.updatedAt = Date()

        do {
            if modelContext.hasChanges {
                try modelContext.save()
            }
            isEditing = false
            load(modelContext: modelContext)
        } catch {
            isEditing = false
        }
    }

    func addTag(modelContext: ModelContext) {
        let trimmedName = newTagName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            return
        }

        if let existing = tags.first(where: { tag in
            tag.name.localizedStandardCompare(trimmedName) == .orderedSame
        }) {
            editTagIDs.insert(existing.id)
            newTagName = ""
            return
        }

        let tag = SessionTag()
        tag.name = trimmedName
        modelContext.insert(tag)
        tags.append(tag)
        tags.sort { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        editTagIDs.insert(tag.id)
        newTagName = ""
    }

    func toggleTag(_ tag: SessionTag) {
        if editTagIDs.contains(tag.id) {
            editTagIDs.remove(tag.id)
        } else {
            editTagIDs.insert(tag.id)
        }
    }

    private func buildBreakdown(from occurrences: [Occurrence]) -> [FillerCount] {
        guard !occurrences.isEmpty else {
            return []
        }
        var counts: [String: Int] = [:]
        for occurrence in occurrences {
            counts[occurrence.fillerText, default: 0] += 1
        }
        let sorted = counts.sorted { lhs, rhs in
            if lhs.value == rhs.value {
                return lhs.key.localizedStandardCompare(rhs.key) == .orderedAscending
            }
            return lhs.value > rhs.value
        }
        return sorted.map { FillerCount(phrase: $0.key, count: $0.value) }
    }

    private func resolveDurationSeconds(for session: Session) -> Double {
        if session.durationSeconds > 0 {
            return session.durationSeconds
        }
        guard let endedAt = session.endedAt else {
            return 0
        }
        return max(endedAt.timeIntervalSince(session.startedAt), 0)
    }

    private func updateExports() {
        guard let summary else {
            clearExports()
            return
        }
        let exportService = ExportService()
        do {
            shareCardURL = try exportService.shareCardURL(for: summary)
            pdfURL = try exportService.pdfReportURL(for: summary)
            exportErrorMessage = nil
        } catch {
            clearExports()
            exportErrorMessage = "Export unavailable."
        }
    }

    private func clearExports() {
        shareCardURL = nil
        pdfURL = nil
        exportErrorMessage = nil
    }
}
