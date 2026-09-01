import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class LiveSessionViewModel {
    private let engine: SessionEngine
    private let clock: ContinuousClock
    private var timerTask: Task<Void, Never>?
    private var activeStart: ContinuousClock.Instant?
    private var accumulatedDuration: Duration = .zero
    private var didStartSession = false
    private var settingsRepository: SettingsRepository?

    var output: SessionOutput
    var elapsed: Duration = .zero
    var topOffenders: [FillerCount] = []
    var isDistractionLockEnabled: Bool = false
    var qualityMessage: String?

    init(engine: SessionEngine = SessionEngine(), clock: ContinuousClock = .init()) {
        self.engine = engine
        self.clock = clock
        self.output = SessionOutput(
            phase: .idle,
            uiState: SessionUIState(
                title: "Preparing session",
                subtitle: "Setting up audio capture.",
                primaryActionTitle: "Start",
                isPrimaryActionEnabled: false,
                secondaryActionTitle: nil,
                isSecondaryActionEnabled: false,
                banner: nil
            ),
            currentRunID: nil,
            totalFillers: 0,
            fillerPerMinute: 0,
            error: nil
        )
        Task {
            await refreshSnapshot()
        }
    }

    var statusText: String {
        output.uiState.title
    }

    var bannerText: String? {
        if let banner = output.uiState.banner {
            return banner
        }
        switch output.phase {
        case .paused:
            "Session paused."
        case .finalizing:
            "Finalizing session..."
        default:
            nil
        }
    }

    var primaryActionTitle: String {
        output.uiState.primaryActionTitle
    }

    var primaryActionEnabled: Bool {
        output.uiState.isPrimaryActionEnabled
    }

    var primaryActionSymbol: String {
        switch output.phase {
        case .listening:
            "pause.fill"
        case .paused:
            "play.fill"
        case .finalizing:
            "hourglass"
        case .error:
            "arrow.clockwise"
        case .requestingPermissions:
            "person.crop.circle.badge.questionmark"
        case .ready, .idle:
            "mic.fill"
        }
    }

    var secondaryActionTitle: String? {
        output.uiState.secondaryActionTitle
    }

    var secondaryActionEnabled: Bool {
        output.uiState.isSecondaryActionEnabled
    }

    var secondaryActionSymbol: String {
        output.phase == .error ? "arrow.counterclockwise" : "stop.fill"
    }

    var listeningIndicatorText: String {
        switch output.phase {
        case .listening:
            "Listening"
        case .paused:
            "Paused"
        case .finalizing:
            "Finalizing"
        case .error:
            "Needs attention"
        case .requestingPermissions:
            "Requesting access"
        case .ready, .idle:
            "Ready"
        }
    }

    var listeningIndicatorSymbol: String {
        switch output.phase {
        case .listening:
            "waveform"
        case .paused:
            "pause.circle"
        case .finalizing:
            "hourglass"
        case .error:
            "exclamationmark.triangle"
        case .requestingPermissions:
            "person.crop.circle.badge.questionmark"
        case .ready, .idle:
            "mic"
        }
    }

    var qualitySymbol: String {
        "exclamationmark.triangle"
    }

    var displayOffenders: [FillerCount] {
        let sorted = topOffenders.sorted { lhs, rhs in
            if lhs.count == rhs.count {
                return lhs.phrase.localizedStandardCompare(rhs.phrase) == .orderedAscending
            }
            return lhs.count > rhs.count
        }
        var results = Array(sorted.prefix(3))
        let defaults = ["um", "uh", "like", "you know", "so"]
        for phrase in defaults where results.count < 3 {
            if results.contains(where: { $0.phrase == phrase }) {
                continue
            }
            results.append(FillerCount(phrase: phrase, count: 0))
        }
        return results
    }

    func onAppear() {
        if didStartSession {
            return
        }
        didStartSession = true
        Task {
            await startSession()
        }
    }

    func onDisappear() {
        stopTimer()
    }

    func configure(modelContext: ModelContext) {
        if settingsRepository != nil {
            return
        }
        let repository = SettingsRepository(modelContext: modelContext)
        settingsRepository = repository
        do {
            let settings = try repository.loadSettings()
            isDistractionLockEnabled = settings.distractionLockEnabled
        } catch {
            isDistractionLockEnabled = false
        }
    }

    func handlePrimaryAction() {
        Task {
            await performPrimaryAction()
        }
    }

    func handleSecondaryAction() {
        Task {
            await performSecondaryAction()
        }
    }

    func setDistractionLockEnabled(_ enabled: Bool) {
        isDistractionLockEnabled = enabled
        guard let settingsRepository else {
            return
        }
        do {
            try settingsRepository.update { settings in
                settings.distractionLockEnabled = enabled
            }
        } catch {
            // Best-effort persistence; leave the UI state as-is.
        }
    }

    func updateTopOffenders(_ offenders: [FillerCount], fillerPerMinute: Double) {
        topOffenders = offenders
        let total = offenders.reduce(0) { $0 + $1.count }
        Task {
            output = await engine.updateTotals(totalFillers: total, fillerPerMinute: fillerPerMinute)
        }
    }

    func updateQuality(confidence: Double?, noiseLevel: Double?, hasOverlappingSpeech: Bool) {
        let confidenceValue = confidence ?? 1
        let noiseValue = noiseLevel ?? 0

        if hasOverlappingSpeech {
            qualityMessage = "Overlapping speech; counts may be off."
            return
        }

        if noiseValue > 0.7 {
            qualityMessage = "Noisy room; counts may be off."
            return
        }

        if confidenceValue < 0.6 {
            qualityMessage = "Low confidence; counts may be off."
            return
        }

        qualityMessage = nil
    }

    private func refreshSnapshot() async {
        output = await engine.snapshot()
    }

    private func performPrimaryAction() async {
        switch output.phase {
        case .idle, .ready:
            await startSession()
        case .listening:
            await pauseSession()
        case .paused:
            await resumeSession()
        case .error:
            await resetSession()
        case .requestingPermissions:
            output = await engine.beginPermissionRequest()
        case .finalizing:
            break
        }
    }

    private func performSecondaryAction() async {
        switch output.phase {
        case .listening, .paused:
            await stopSession()
        case .error:
            await resetSession()
        case .idle, .ready, .requestingPermissions, .finalizing:
            break
        }
    }

    private func startSession() async {
        resetTimer()
        qualityMessage = nil
        output = await engine.startSession()
        startTimer()
    }

    private func pauseSession() async {
        output = await engine.pauseSession()
        pauseTimer()
    }

    private func resumeSession() async {
        output = await engine.resumeSession()
        startTimer()
    }

    private func stopSession() async {
        output = await engine.stopSession()
        pauseTimer()
        try? await Task.sleep(for: .milliseconds(600))
        output = await engine.completeFinalization(success: true)
        resetTimer()
    }

    private func resetSession() async {
        output = await engine.resetSession()
        qualityMessage = nil
        resetTimer()
    }

    private func startTimer() {
        timerTask?.cancel()
        if activeStart == nil {
            activeStart = clock.now
        }
        timerTask = Task { [clock] @MainActor in
            while !Task.isCancelled {
                if let activeStart {
                    elapsed = accumulatedDuration + clock.duration(from: activeStart, to: clock.now)
                }
                try? await Task.sleep(for: .seconds(1))
            }
        }
    }

    private func pauseTimer() {
        if let activeStart {
            accumulatedDuration += clock.duration(from: activeStart, to: clock.now)
        }
        activeStart = nil
        elapsed = accumulatedDuration
        stopTimer()
    }

    private func stopTimer() {
        timerTask?.cancel()
        timerTask = nil
    }

    private func resetTimer() {
        accumulatedDuration = .zero
        elapsed = .zero
        activeStart = nil
        stopTimer()
    }
}
