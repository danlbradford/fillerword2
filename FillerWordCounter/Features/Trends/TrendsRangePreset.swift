import Foundation

enum TrendsRangePreset: String, CaseIterable, Hashable {
    case last7Days
    case last30Days
    case last90Days
    case last6Months
    case lastYear
    case all

    var label: String {
        switch self {
        case .last7Days:
            "7d"
        case .last30Days:
            "30d"
        case .last90Days:
            "90d"
        case .last6Months:
            "6mo"
        case .lastYear:
            "1y"
        case .all:
            "All"
        }
    }

    var usesWeeklyBins: Bool {
        switch self {
        case .last7Days, .last30Days, .last90Days:
            false
        case .last6Months, .lastYear, .all:
            true
        }
    }

    var supportsHeatmap: Bool {
        switch self {
        case .last30Days, .last90Days:
            true
        case .last7Days, .last6Months, .lastYear, .all:
            false
        }
    }

    func dateInterval(endingAt endDate: Date) -> DateInterval? {
        let calendar = Calendar.current
        switch self {
        case .last7Days:
            return DateInterval(
                start: calendar.date(byAdding: .day, value: -7, to: endDate) ?? endDate,
                end: endDate
            )
        case .last30Days:
            return DateInterval(
                start: calendar.date(byAdding: .day, value: -30, to: endDate) ?? endDate,
                end: endDate
            )
        case .last90Days:
            return DateInterval(
                start: calendar.date(byAdding: .day, value: -90, to: endDate) ?? endDate,
                end: endDate
            )
        case .last6Months:
            return DateInterval(
                start: calendar.date(byAdding: .month, value: -6, to: endDate) ?? endDate,
                end: endDate
            )
        case .lastYear:
            return DateInterval(
                start: calendar.date(byAdding: .year, value: -1, to: endDate) ?? endDate,
                end: endDate
            )
        case .all:
            return nil
        }
    }
}
