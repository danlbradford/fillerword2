import Foundation

struct SessionMetrics: Sendable {
    var totalFillers: Int
    var fillerPerMinute: Double
    var deltaFromPrevious: Double?
    var worstMinuteCount: Int
    var firstFillerOffsetSeconds: Double?
    var longestCleanStreakSeconds: Double
}
