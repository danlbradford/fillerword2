import Foundation

struct SessionMetricsCalculator: Sendable {
    func computeMetrics(
        occurrences: [Occurrence],
        activeDurationSeconds: Double,
        previousFillerPerMinute: Double?
    ) -> SessionMetrics {
        let totalFillers = occurrences.count
        let fillerPerMinute = activeDurationSeconds > 0
            ? Double(totalFillers) / (activeDurationSeconds / 60.0)
            : 0

        let deltaFromPrevious: Double?
        if let previousFillerPerMinute, previousFillerPerMinute > 0 {
            deltaFromPrevious = (previousFillerPerMinute - fillerPerMinute) / previousFillerPerMinute
        } else {
            deltaFromPrevious = nil
        }

        let sortedOccurrences = occurrences.sorted { $0.startOffsetSeconds < $1.startOffsetSeconds }
        let worstMinuteCount = maxFillersInOneMinute(occurrences: sortedOccurrences)
        let firstFillerOffsetSeconds = sortedOccurrences.first?.startOffsetSeconds
        let longestCleanStreakSeconds = longestGapBetweenFillers(
            occurrences: sortedOccurrences,
            activeDurationSeconds: activeDurationSeconds
        )

        return SessionMetrics(
            totalFillers: totalFillers,
            fillerPerMinute: fillerPerMinute,
            deltaFromPrevious: deltaFromPrevious,
            worstMinuteCount: worstMinuteCount,
            firstFillerOffsetSeconds: firstFillerOffsetSeconds,
            longestCleanStreakSeconds: longestCleanStreakSeconds
        )
    }

    private func maxFillersInOneMinute(occurrences: [Occurrence]) -> Int {
        guard !occurrences.isEmpty else {
            return 0
        }

        var maxCount = 1
        var startIndex = 0
        for endIndex in 0..<occurrences.count {
            let endTime = occurrences[endIndex].startOffsetSeconds
            while occurrences[startIndex].startOffsetSeconds < endTime - 60 {
                startIndex += 1
            }
            let count = endIndex - startIndex + 1
            if count > maxCount {
                maxCount = count
            }
        }
        return maxCount
    }

    private func longestGapBetweenFillers(
        occurrences: [Occurrence],
        activeDurationSeconds: Double
    ) -> Double {
        guard !occurrences.isEmpty else {
            return activeDurationSeconds
        }

        var longestGap = max(occurrences.first?.startOffsetSeconds ?? 0, 0)
        for index in 1..<occurrences.count {
            let gap = occurrences[index].startOffsetSeconds - occurrences[index - 1].endOffsetSeconds
            if gap > longestGap {
                longestGap = gap
            }
        }

        if let last = occurrences.last {
            let tailGap = activeDurationSeconds - last.endOffsetSeconds
            if tailGap > longestGap {
                longestGap = max(tailGap, 0)
            }
        }

        return max(longestGap, 0)
    }
}
