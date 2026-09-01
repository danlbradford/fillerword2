import Foundation

struct SessionOutput: Sendable {
    var phase: SessionPhase
    var uiState: SessionUIState
    var currentRunID: UUID?
    var totalFillers: Int
    var fillerPerMinute: Double
    var error: SessionEngineError?
}
