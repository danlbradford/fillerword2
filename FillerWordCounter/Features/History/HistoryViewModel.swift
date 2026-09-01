import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class HistoryViewModel {
    var sessions: [Session] = []
    var tags: [SessionTag] = []
    var selectedPreset: HistoryDateRangePreset = .all
    var selectedTagID: UUID?
    var customStartDate: Date
    var customEndDate: Date

    init() {
        let calendar = Calendar.current
        let now = Date()
        customEndDate = now
        customStartDate = calendar.date(byAdding: .day, value: -7, to: now) ?? now
    }

    var hasActiveFilters: Bool {
        selectedPreset != .all || selectedTagID != nil
    }

    func refresh(modelContext: ModelContext) {
        do {
            let tagDescriptor = FetchDescriptor<SessionTag>(
                sortBy: [SortDescriptor(\SessionTag.name, order: .forward)]
            )
            tags = try modelContext.fetch(tagDescriptor)

            if selectedTagID != nil, !tags.contains(where: { $0.id == selectedTagID }) {
                selectedTagID = nil
            }

            let sessionRepository = SessionRepository(modelContext: modelContext)
            let dateInterval = resolveDateInterval()
            let startDate = dateInterval?.start ?? Date.distantPast
            let endDate = dateInterval?.end ?? Date()
            let selectedTag = tags.first { $0.id == selectedTagID }
            sessions = try sessionRepository.fetchSessions(from: startDate, to: endDate, tag: selectedTag)
        } catch {
            sessions = []
            tags = []
        }
    }

    func clearFilters() {
        selectedPreset = .all
        selectedTagID = nil
    }

    private func resolveDateInterval() -> DateInterval? {
        let now = Date()
        let calendar = Calendar.current
        switch selectedPreset {
        case .all:
            return nil
        case .last7Days:
            return DateInterval(start: calendar.date(byAdding: .day, value: -7, to: now) ?? now, end: now)
        case .last30Days:
            return DateInterval(start: calendar.date(byAdding: .day, value: -30, to: now) ?? now, end: now)
        case .last90Days:
            return DateInterval(start: calendar.date(byAdding: .day, value: -90, to: now) ?? now, end: now)
        case .custom:
            let start = min(customStartDate, customEndDate)
            let end = max(customStartDate, customEndDate)
            return DateInterval(start: start, end: end)
        }
    }
}
