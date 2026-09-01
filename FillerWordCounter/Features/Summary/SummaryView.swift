import Charts
import SwiftData
import SwiftUI

struct SummaryView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = SummaryViewModel()

    var body: some View {
        ScrollView {
            if let summary = viewModel.summary {
                VStack(alignment: .leading) {
                    Text(summary.sessionName ?? "Session Summary")
                        .font(.title2)
                        .bold()

                    HStack {
                        VStack(alignment: .leading) {
                            Text("FPM")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(summary.fillerPerMinute, format: .number.precision(.fractionLength(1)))
                                .font(.title3)
                                .bold()
                        }
                        Spacer()
                        VStack(alignment: .leading) {
                            Text("Delta vs last")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            if let delta = viewModel.deltaFromPrevious {
                                Text(delta, format: .percent.precision(.fractionLength(0)))
                                    .font(.title3)
                                    .bold()
                            } else {
                                Text("No previous")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }

                    HStack {
                        VStack(alignment: .leading) {
                            Text("Total fillers")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(summary.totalFillers, format: .number)
                                .font(.title3)
                                .bold()
                        }
                        Spacer()
                        VStack(alignment: .leading) {
                            Text("Duration")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(Duration.seconds(summary.durationSeconds), format: .time(pattern: .minuteSecond))
                                .font(.title3)
                                .bold()
                        }
                    }

                    VStack(alignment: .leading) {
                        Text("Top fillers")
                            .font(.headline)
                        if summary.topFillers.isEmpty {
                            Text("No fillers recorded.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(summary.topFillers) { filler in
                                HStack {
                                    Text(filler.phrase)
                                        .font(.body)
                                    Spacer()
                                    Text(filler.count, format: .number)
                                        .font(.body)
                                        .monospacedDigit()
                                }
                            }
                        }
                    }

                    if !summary.topFillers.isEmpty {
                        Chart(summary.topFillers) { filler in
                            BarMark(
                                x: .value("Filler", filler.phrase),
                                y: .value("Count", filler.count)
                            )
                        }
                        .chartLegend(.hidden)
                        .frame(minHeight: 140)
                    }

                    VStack(alignment: .leading) {
                        Text("Key moments")
                            .font(.headline)
                        if summary.durationSeconds < 60 {
                            Text("Key moments appear after 1 minute.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        } else {
                            HStack {
                                Text("Worst minute")
                                    .font(.subheadline)
                                Spacer()
                                Text(viewModel.worstMinuteCount ?? 0, format: .number)
                                    .font(.subheadline)
                                    .monospacedDigit()
                            }
                            HStack {
                                Text("First filler")
                                    .font(.subheadline)
                                Spacer()
                                if let firstOffset = viewModel.firstFillerOffsetSeconds {
                                    Text(Duration.seconds(firstOffset), format: .time(pattern: .minuteSecond))
                                        .font(.subheadline)
                                        .monospacedDigit()
                                } else {
                                    Text("None")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            HStack {
                                Text("Longest clean streak")
                                    .font(.subheadline)
                                Spacer()
                                if let longestStreak = viewModel.longestCleanStreakSeconds {
                                    Text(Duration.seconds(longestStreak), format: .time(pattern: .minuteSecond))
                                        .font(.subheadline)
                                        .monospacedDigit()
                                } else {
                                    Text("None")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }

                    HStack {
                        Button("Share Card", systemImage: "square.and.arrow.up") {
                            viewModel.shareCard()
                        }
                        .buttonStyle(.borderedProminent)

                        Button("Export PDF", systemImage: "doc.richtext") {
                            viewModel.exportPDF()
                        }
                        .buttonStyle(.bordered)

                        Button("Report issue", systemImage: "exclamationmark.bubble") {
                            viewModel.reportIssue()
                        }
                        .buttonStyle(.bordered)
                    }
                }
                .padding()
            } else {
                ContentUnavailableView(
                    "No summary yet",
                    systemImage: "chart.bar.xaxis",
                    description: Text("Finish a session to see your stats.")
                )
                .padding()
            }
        }
        .navigationTitle("Summary")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            viewModel.loadLatestSummary(modelContext: modelContext)
        }
    }
}
