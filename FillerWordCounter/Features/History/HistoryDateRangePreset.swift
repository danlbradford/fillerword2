import Foundation

enum HistoryDateRangePreset: String, CaseIterable, Hashable {
    case all
    case last7Days
    case last30Days
    case last90Days
    case custom

    var label: String {
        switch self {
        case .all:
            "All"
        case .last7Days:
            "7d"
        case .last30Days:
            "30d"
        case .last90Days:
            "90d"
        case .custom:
            "Custom"
        }
    }
}
