import Foundation

enum TrendsMetric: String, CaseIterable, Hashable {
    case fillerPerMinute
    case totalFillers

    var label: String {
        switch self {
        case .fillerPerMinute:
            "FPM"
        case .totalFillers:
            "Total"
        }
    }
}
