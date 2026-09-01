import Foundation
import SwiftData
import Observation

@MainActor
@Observable
final class HomeViewModel {
    var latestSession: Session?
    var recentSessions: [Session] = []
    var weeklyAverageFPM: Double?
    var currentStreak: Int?

    func refresh(modelContext: ModelContext) {
        let sessionRepository = SessionRepository(modelContext: modelContext)

        do {
            let recent = try sessionRepository.fetchRecent(limit: 5)
            latestSession = recent.first
            recentSessions = recent

            let calendar = Calendar.current
            let endDate = Date()
            let startDate = calendar.date(byAdding: .day, value: -7, to: endDate) ?? endDate
            let weeklySessions = try sessionRepository.fetchSessions(from: startDate, to: endDate, tag: nil)
            weeklyAverageFPM = averageFPM(for: weeklySessions)

            let streakSessions = try sessionRepository.fetchRecent(limit: 10)
            currentStreak = computeStreak(from: streakSessions)
        } catch {
            latestSession = nil
            recentSessions = []
            weeklyAverageFPM = nil
            currentStreak = nil
        }
    }

    func startSession() {
        // Hook up to SessionEngine when live session flow is wired.
    }

    func startDemoSession(modelContext: ModelContext) {
        let sessionRepository = SessionRepository(modelContext: modelContext)
        let occurrenceRepository = OccurrenceRepository(modelContext: modelContext)
        let metricsCalculator = SessionMetricsCalculator()

        do {
            let recent = try sessionRepository.fetchRecent(limit: 10)
            if recent.contains(where: { $0.isDemo }) {
                return
            }

            let startedAt = Date().addingTimeInterval(-300)
            let session = sessionRepository.createSession(startedAt: startedAt, localeIdentifier: Locale.current.identifier)
            session.isDemo = true
            session.name = "Demo Session"

            let run = Run(startedAt: startedAt)
            run.session = session
            modelContext.insert(run)

            let durationSeconds: Double = 300
            let samples: [(String, Double)] = [
                ("um", 12),
                ("like", 32),
                ("um", 58),
                ("you know", 76),
                ("uh", 103),
                ("um", 132),
                ("like", 160),
                ("um", 188),
                ("uh", 214),
                ("you know", 248),
            ]

            let occurrences = samples.map { phrase, offset in
                let occurrence = Occurrence()
                occurrence.fillerText = phrase
                occurrence.startOffsetSeconds = offset
                occurrence.endOffsetSeconds = offset + 0.5
                return occurrence
            }

            occurrenceRepository.addOccurrences(occurrences, to: session, run: run)
            let metrics = metricsCalculator.computeMetrics(
                occurrences: occurrences,
                activeDurationSeconds: durationSeconds,
                previousFillerPerMinute: nil
            )

            let topFillerName = topFiller(from: occurrences)
            sessionRepository.finalizeSession(
                session: session,
                endedAt: startedAt.addingTimeInterval(durationSeconds),
                activeDurationSeconds: durationSeconds,
                metrics: metrics,
                topFillerName: topFillerName
            )

            try occurrenceRepository.save()
            try sessionRepository.save()
            refresh(modelContext: modelContext)
        } catch {
            // Demo mode is optional; ignore failures.
        }
    }

    func showHistory() {
        // Navigation wiring to History view will go here.
    }

    private func averageFPM(for sessions: [Session]) -> Double? {
        let values = sessions.map { $0.fillerPerMinute }
        guard !values.isEmpty else {
            return nil
        }
        let total = values.reduce(0, +)
        return total / Double(values.count)
    }

    private func computeStreak(from sessions: [Session]) -> Int? {
        guard !sessions.isEmpty else {
            return nil
        }

        let sorted = sessions.sorted { $0.startedAt > $1.startedAt }
        var streak = 0

        for index in sorted.indices {
            let windowEnd = min(index + 5, sorted.count)
            let window = Array(sorted[index..<windowEnd])
            let windowAverage = averageFPM(for: window) ?? 0
            if sorted[index].fillerPerMinute <= windowAverage {
                streak += 1
            } else {
                break
            }
        }

        return streak > 0 ? streak : nil
    }

    private func topFiller(from occurrences: [Occurrence]) -> String? {
        var counts: [String: Int] = [:]
        for occurrence in occurrences {
            counts[occurrence.fillerText, default: 0] += 1
        }
        return counts.max(by: { $0.value < $1.value })?.key
    }
}
