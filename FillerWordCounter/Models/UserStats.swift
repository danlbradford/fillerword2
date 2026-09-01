import Foundation
import SwiftData

@Model
final class UserStats {
    var id: UUID = UUID()
    var bestFPM: Double?
    var currentStreak: Int = 0
    var lastSessionAt: Date?
    var lastUpdatedAt: Date = Date()
}
