import XCTest
@testable import FillerWordCounter

final class SessionMetricsCalculatorTests: XCTestCase {
    func testMetricsComputeFpmAndDelta() {
        let occurrences = makeOccurrences(starts: [0, 10, 20, 30, 40])
        let metrics = SessionMetricsCalculator().computeMetrics(
            occurrences: occurrences,
            activeDurationSeconds: 100,
            previousFillerPerMinute: 4
        )

        XCTAssertEqual(metrics.totalFillers, 5)
        XCTAssertEqual(metrics.fillerPerMinute, 3, accuracy: 0.001)
        XCTAssertEqual(metrics.deltaFromPrevious ?? 0, 0.25, accuracy: 0.001)
    }

    func testMetricsWorstMinuteAndFirstFiller() {
        let occurrences = makeOccurrences(starts: [0, 10, 30, 70])
        let metrics = SessionMetricsCalculator().computeMetrics(
            occurrences: occurrences,
            activeDurationSeconds: 120,
            previousFillerPerMinute: nil
        )

        XCTAssertEqual(metrics.worstMinuteCount, 3)
        XCTAssertEqual(metrics.firstFillerOffsetSeconds, 0, accuracy: 0.001)
    }

    func testMetricsLongestCleanStreak() {
        let occurrences = makeOccurrences(starts: [0, 20, 80], duration: 0.5)
        let metrics = SessionMetricsCalculator().computeMetrics(
            occurrences: occurrences,
            activeDurationSeconds: 120,
            previousFillerPerMinute: nil
        )

        XCTAssertEqual(metrics.longestCleanStreakSeconds, 59.5, accuracy: 0.001)
    }

    private func makeOccurrences(starts: [Double], duration: Double = 0.5) -> [Occurrence] {
        starts.map { start in
            let occurrence = Occurrence()
            occurrence.fillerText = "um"
            occurrence.startOffsetSeconds = start
            occurrence.endOffsetSeconds = start + duration
            return occurrence
        }
    }
}
