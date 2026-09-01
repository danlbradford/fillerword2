import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class TrendsViewModel {
    var range: TrendsRangePreset = .last30Days
    var metric: TrendsMetric = .fillerPerMinute
    var points: [TrendsPoint] = []
    var heatmapCells: [TrendsHeatmapCell] = []

    var hasData: Bool {
        points.contains { $0.value > 0 }
    }

    var showHeatmap: Bool {
        range.supportsHeatmap && !heatmapCells.isEmpty
    }

    func refresh(modelContext: ModelContext) {
        let sessionRepository = SessionRepository(modelContext: modelContext)
        let now = Date()

        do {
            let interval = range.dateInterval(endingAt: now)
            let startDate = interval?.start ?? Date.distantPast
            let endDate = interval?.end ?? now
            let sessions = try sessionRepository.fetchSessions(from: startDate, to: endDate, tag: nil)

            if sessions.isEmpty {
                points = []
                heatmapCells = []
                return
            }

            let seriesStart = interval?.start ?? (sessions.map(\.startedAt).min() ?? startDate)
            let seriesEnd = interval?.end ?? now
            points = buildPoints(
                sessions: sessions,
                startDate: seriesStart,
                endDate: seriesEnd,
                usingWeekly: range.usesWeeklyBins
            )

            if range.supportsHeatmap {
                heatmapCells = buildHeatmapCells(
                    sessions: sessions,
                    startDate: seriesStart,
                    endDate: seriesEnd
                )
            } else {
                heatmapCells = []
            }
        } catch {
            points = []
            heatmapCells = []
        }
    }

    private func buildPoints(
        sessions: [Session],
        startDate: Date,
        endDate: Date,
        usingWeekly: Bool
    ) -> [TrendsPoint] {
        let calendar = Calendar.current
        let buckets = bucketSessions(sessions, usingWeekly: usingWeekly)

        var points: [TrendsPoint] = []
        var currentDate = usingWeekly
            ? startOfWeek(for: startDate)
            : calendar.startOfDay(for: startDate)
        let endBucket = usingWeekly
            ? startOfWeek(for: endDate)
            : calendar.startOfDay(for: endDate)

        while currentDate <= endBucket {
            let sessionsForBucket = buckets[currentDate] ?? []
            let value = metricValue(for: sessionsForBucket)
            points.append(TrendsPoint(date: currentDate, value: value))
            currentDate = advanceDate(currentDate, usingWeekly: usingWeekly, calendar: calendar)
        }

        let maxPoints = 180
        if points.count > maxPoints {
            let stride = max(1, points.count / maxPoints)
            points = points.enumerated().compactMap { index, value in
                index.isMultiple(of: stride) ? value : nil
            }
        }

        return points
    }

    private func buildHeatmapCells(
        sessions: [Session],
        startDate: Date,
        endDate: Date
    ) -> [TrendsHeatmapCell] {
        let calendar = Calendar.current
        let buckets = bucketSessions(sessions, usingWeekly: false)
        let startDay = calendar.startOfDay(for: startDate)
        let endDay = calendar.startOfDay(for: endDate)

        var cells: [TrendsHeatmapCell] = []
        var currentDate = startDay
        while currentDate <= endDay {
            let sessionsForDay = buckets[currentDate] ?? []
            let value = metricValue(for: sessionsForDay)
            cells.append(TrendsHeatmapCell(date: currentDate, value: value, level: 0))
            guard let nextDate = calendar.date(byAdding: .day, value: 1, to: currentDate) else {
                break
            }
            currentDate = nextDate
        }

        let nonZeroValues = cells.map(\.value).filter { $0 > 0 }.sorted()
        guard let lowThreshold = percentile(nonZeroValues, percentile: 0.25),
              let highThreshold = percentile(nonZeroValues, percentile: 0.75) else {
            return cells
        }

        return cells.map { cell in
            let level: Int
            if cell.value == 0 {
                level = 0
            } else if cell.value <= lowThreshold {
                level = 1
            } else if cell.value <= highThreshold {
                level = 2
            } else {
                level = 3
            }
            return TrendsHeatmapCell(date: cell.date, value: cell.value, level: level)
        }
    }

    private func bucketSessions(_ sessions: [Session], usingWeekly: Bool) -> [Date: [Session]] {
        let calendar = Calendar.current
        var buckets: [Date: [Session]] = [:]
        for session in sessions {
            let bucketDate = usingWeekly
                ? startOfWeek(for: session.startedAt)
                : calendar.startOfDay(for: session.startedAt)
            buckets[bucketDate, default: []].append(session)
        }
        return buckets
    }

    private func startOfWeek(for date: Date) -> Date {
        let calendar = Calendar.current
        return calendar.dateInterval(of: .weekOfYear, for: date)?.start ?? calendar.startOfDay(for: date)
    }

    private func advanceDate(_ date: Date, usingWeekly: Bool, calendar: Calendar) -> Date {
        let component: Calendar.Component = usingWeekly ? .weekOfYear : .day
        return calendar.date(byAdding: component, value: 1, to: date) ?? date
    }

    private func metricValue(for sessions: [Session]) -> Double {
        guard !sessions.isEmpty else {
            return 0
        }
        switch metric {
        case .fillerPerMinute:
            let total = sessions.reduce(0) { $0 + $1.fillerPerMinute }
            return total / Double(sessions.count)
        case .totalFillers:
            return Double(sessions.reduce(0) { $0 + $1.totalFillers })
        }
    }

    private func percentile(_ values: [Double], percentile: Double) -> Double? {
        guard !values.isEmpty else {
            return nil
        }
        let index = Int(Double(values.count - 1) * percentile)
        return values[index]
    }
}
