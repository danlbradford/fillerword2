import Foundation

actor SessionEngine {
    private(set) var phase: SessionPhase = .idle
    private(set) var currentRunID: UUID?
    private(set) var totalFillers: Int = 0
    private(set) var fillerPerMinute: Double = 0
    private(set) var lastError: SessionEngineError?

    func snapshot() -> SessionOutput {
        makeOutput(banner: lastError?.userMessage)
    }

    func beginPermissionRequest() -> SessionOutput {
        transition(to: .requestingPermissions, banner: "Requesting permissions…")
    }

    func resolvePermissions(granted: Bool) -> SessionOutput {
        granted ? transition(to: .ready, banner: nil) : moveToError(.permissionDenied)
    }

    func startSession() -> SessionOutput {
        if currentRunID == nil {
            currentRunID = UUID()
        }
        return transition(to: .listening, banner: nil)
    }

    func pauseSession(reason: SessionEngineError? = nil) -> SessionOutput {
        if let reason {
            lastError = reason
        }
        return transition(to: .paused, banner: reason?.userMessage)
    }

    func resumeSession() -> SessionOutput {
        transition(to: .listening, banner: nil)
    }

    func stopSession() -> SessionOutput {
        transition(to: .finalizing, banner: "Finalizing session…")
    }

    func completeFinalization(success: Bool) -> SessionOutput {
        if success {
            currentRunID = nil
            return transition(to: .ready, banner: nil)
        }
        return moveToError(.engineFailure(reason: "finalize_failed"))
    }

    func resetSession() -> SessionOutput {
        totalFillers = 0
        fillerPerMinute = 0
        currentRunID = nil
        return transition(to: .ready, banner: nil)
    }

    func handleInterruption() -> SessionOutput {
        pauseSession(reason: .interrupted)
    }

    func handleRouteChange() -> SessionOutput {
        pauseSession(reason: .routeChanged)
    }

    func reportEngineFailure(reason: String) -> SessionOutput {
        moveToError(.engineFailure(reason: reason))
    }

    func updateTotals(totalFillers: Int, fillerPerMinute: Double) -> SessionOutput {
        self.totalFillers = totalFillers
        self.fillerPerMinute = fillerPerMinute
        return makeOutput(banner: lastError?.userMessage)
    }

    private func transition(to next: SessionPhase, banner: String?) -> SessionOutput {
        guard isAllowedTransition(from: phase, to: next) else {
            return moveToError(.invalidTransition(from: phase, to: next))
        }
        phase = next
        if next != .error {
            lastError = nil
        }
        return makeOutput(banner: banner)
    }

    private func moveToError(_ error: SessionEngineError) -> SessionOutput {
        phase = .error
        lastError = error
        currentRunID = nil
        return makeOutput(banner: error.userMessage)
    }

    private func makeOutput(banner: String?) -> SessionOutput {
        SessionOutput(
            phase: phase,
            uiState: uiState(for: phase, banner: banner),
            currentRunID: currentRunID,
            totalFillers: totalFillers,
            fillerPerMinute: fillerPerMinute,
            error: lastError
        )
    }

    private func uiState(for phase: SessionPhase, banner: String?) -> SessionUIState {
        switch phase {
        case .idle:
            return SessionUIState(
                title: "Ready when you are",
                subtitle: "Request permissions to begin.",
                primaryActionTitle: "Enable Permissions",
                isPrimaryActionEnabled: true,
                secondaryActionTitle: nil,
                isSecondaryActionEnabled: false,
                banner: banner
            )
        case .requestingPermissions:
            return SessionUIState(
                title: "Requesting permissions",
                subtitle: "Follow the system prompts.",
                primaryActionTitle: "Waiting",
                isPrimaryActionEnabled: false,
                secondaryActionTitle: nil,
                isSecondaryActionEnabled: false,
                banner: banner
            )
        case .ready:
            return SessionUIState(
                title: "Ready to start",
                subtitle: "Start a new session to track fillers.",
                primaryActionTitle: "Start Session",
                isPrimaryActionEnabled: true,
                secondaryActionTitle: nil,
                isSecondaryActionEnabled: false,
                banner: banner
            )
        case .listening:
            return SessionUIState(
                title: "Listening",
                subtitle: "Counting fillers in real time.",
                primaryActionTitle: "Pause",
                isPrimaryActionEnabled: true,
                secondaryActionTitle: "Stop",
                isSecondaryActionEnabled: true,
                banner: banner
            )
        case .paused:
            return SessionUIState(
                title: "Paused",
                subtitle: "Resume when you are ready.",
                primaryActionTitle: "Resume",
                isPrimaryActionEnabled: true,
                secondaryActionTitle: "Stop",
                isSecondaryActionEnabled: true,
                banner: banner
            )
        case .finalizing:
            return SessionUIState(
                title: "Finalizing",
                subtitle: "Wrapping up your session.",
                primaryActionTitle: "Finalizing",
                isPrimaryActionEnabled: false,
                secondaryActionTitle: nil,
                isSecondaryActionEnabled: false,
                banner: banner
            )
        case .error:
            return SessionUIState(
                title: "Session error",
                subtitle: lastError?.userMessage,
                primaryActionTitle: "Try Again",
                isPrimaryActionEnabled: true,
                secondaryActionTitle: "Reset",
                isSecondaryActionEnabled: true,
                banner: banner
            )
        }
    }

    private func isAllowedTransition(from: SessionPhase, to: SessionPhase) -> Bool {
        switch (from, to) {
        case (.idle, .requestingPermissions):
            true
        case (.requestingPermissions, .ready), (.requestingPermissions, .error):
            true
        case (.ready, .listening):
            true
        case (.listening, .paused), (.paused, .listening):
            true
        case (.listening, .finalizing), (.paused, .finalizing):
            true
        case (.finalizing, .ready), (.finalizing, .error):
            true
        case (.error, .ready):
            true
        default:
            false
        }
    }
}
