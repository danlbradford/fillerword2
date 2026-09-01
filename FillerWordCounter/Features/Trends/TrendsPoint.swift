import Foundation

struct TrendsPoint: Identifiable, Sendable {
    var date: Date
    var value: Double

    var id: Date {
        date
    }
}
