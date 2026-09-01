import Foundation
import SwiftData

@Model
final class Goal {
    var id: UUID = UUID()
    var targetFPM: Double = 0
    var isActive: Bool = false
    var createdAt: Date = Date()
}
