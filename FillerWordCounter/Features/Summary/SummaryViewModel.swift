import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class SummaryViewModel {
    var summary: SessionSummary?
    var deltaFromPrevious: Double?
    var worstMinuteCount: Int?
    var firstFillerOffsetSeconds: Double?
    var longestCleanStreakSeconds: Double?

    func loadLatestSummary(modelContext: ModelContext) {
        let sessionRepository = SessionRepository(modelContext: modelContext)
        let occurrenceRepository = OccurrenceRepository(modelContext: modelContext)

        do {
            let sessions = try sessionRepository.fetchRecent(limit: 2)
            guard let currentSession = sessions.first else {
                summary = nil
                deltaFromPrevious = nil
                worstMinuteCount = nil
                firstFillerOffsetSeconds = nil
                longestCleanStreakSeconds = nil
                return
            }

            let occurrences = try occurrenceRepository.fetchOccurrences(for: currentSession)
            let topFillers = buildTopFillers(from: occurrences, limit: 5)
            let durationSeconds = resolveDurationSeconds(for: currentSession)
            let previousFPM = sessions.count > 1 ? sessions[1].fillerPerMinute : nil
            let metrics = SessionMetricsCalculator().computeMetrics(
                occurrences: occurrences,
                activeDurationSeconds: durationSeconds,
                previousFillerPerMinute: previousFPM
            )

            summary = SessionSummary(
                sessionDate: currentSession.endedAt ?? currentSession.startedAt,
                durationSeconds: durationSeconds,
                totalFillers: currentSession.totalFillers,
                fillerPerMinute: currentSession.fillerPerMinute,
                topFillers: topFillers,
                localeIdentifier: currentSession.localeIdentifier,
                sessionName: currentSession.name
            )

            deltaFromPrevious = metrics.deltaFromPrevious
            worstMinuteCount = metrics.worstMinuteCount
            firstFillerOffsetSeconds = metrics.firstFillerOffsetSeconds
            longestCleanStreakSeconds = metrics.longestCleanStreakSeconds
        } catch {
            summary = nil
            deltaFromPrevious = nil
            worstMinuteCount = nil
            firstFillerOffsetSeconds = nil
            longestCleanStreakSeconds = nil
        }
    }

    func shareCard() {
    }

    func exportPDF() {
    }

    func reportIssue() {
    }

    private func buildTopFillers(from occurrences: [Occurrence], limit: Int) -> [FillerCount] {
        guard !occurrences.isEmpty else {
            return []
        }
        var counts: [String: Int] = [:]
        for occurrence in occurrences {
            let phrase = occurrence.fillerText
            counts[phrase, default: 0] += 1
        }
        let sorted = counts.sorted { lhs, rhs in
            if lhs.value == rhs.value {
                return lhs.key.localizedStandardCompare(rhs.key) == .orderedAscending
            }
            return lhs.value > rhs.value
        }
        return sorted.prefix(limit).map { FillerCount(phrase: $0.key, count: $0.value) }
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
}
