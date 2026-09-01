import Foundation

struct TrendsHeatmapCell: Identifiable, Sendable {
    var date: Date
    var value: Double
    var level: Int

    var id: Date {
        date
    }
}
