import SwiftData
import SwiftUI

struct SessionDetailView: View {
    let sessionID: UUID

    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: SessionDetailViewModel

    init(sessionID: UUID) {
        self.sessionID = sessionID
        _viewModel = State(initialValue: SessionDetailViewModel(sessionID: sessionID))
    }

    var body: some View {
        ScrollView {
            if let session = viewModel.session, let summary = viewModel.summary {
                VStack(alignment: .leading) {
                    Text(viewModel.navigationTitle)
                        .font(.title2)
                        .bold()

                    HStack {
                        Text(summary.sessionDate, format: .dateTime.weekday(.abbreviated).month(.abbreviated).day().hour().minute())
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Spacer()
                        if session.isDemo {
                            Text("Demo")
                                .font(.caption)
                                .padding(.horizontal)
                                .padding(.vertical)
                                .background(.thinMaterial, in: .rect(cornerRadius: 8))
                        }
                    }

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
                            Text("Total")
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

                    HStack {
                        Text("Top filler")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(session.topFillerName ?? "None")
                            .font(.subheadline)
                    }

                    VStack(alignment: .leading) {
                        Text("Breakdown")
                            .font(.headline)
                        if viewModel.breakdown.isEmpty {
                            Text("No fillers detected.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(viewModel.breakdown) { filler in
                                let total = max(summary.totalFillers, 1)
                                let fraction = Double(filler.count) / Double(total)
                                VStack(alignment: .leading) {
                                    HStack {
                                        Text(filler.phrase)
                                            .font(.body)
                                        Spacer()
                                        Text(filler.count, format: .number)
                                            .font(.body)
                                            .monospacedDigit()
                                        Text(fraction, format: .percent.precision(.fractionLength(0)))
                                            .font(.footnote)
                                            .foregroundStyle(.secondary)
                                    }
                                    ProgressView(value: fraction)
                                }
                            }
                        }
                    }

                    VStack(alignment: .leading) {
                        Text("Tags")
                            .font(.headline)
                        if let tags = session.tags, !tags.isEmpty {
                            let names = tags.map(\.name).sorted()
                            Text(names.joined(separator: ", "))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        } else {
                            Text("No tags yet.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }

                    HStack {
                        if let shareCardURL = viewModel.shareCardURL {
                            ShareLink(item: shareCardURL) {
                                Label("Share Card", systemImage: "square.and.arrow.up")
                            }
                            .buttonStyle(.borderedProminent)
                        } else {
                            Button("Share Card", systemImage: "square.and.arrow.up") {}
                                .buttonStyle(.borderedProminent)
                                .disabled(true)
                        }

                        if let pdfURL = viewModel.pdfURL {
                            ShareLink(item: pdfURL) {
                                Label("Export PDF", systemImage: "doc.richtext")
                            }
                            .buttonStyle(.bordered)
                        } else {
                            Button("Export PDF", systemImage: "doc.richtext") {}
                                .buttonStyle(.bordered)
                                .disabled(true)
                        }

                        Button("Report issue", systemImage: "exclamationmark.bubble") {
                        }
                        .buttonStyle(.bordered)
                    }

                    if let exportErrorMessage = viewModel.exportErrorMessage {
                        Text(exportErrorMessage)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding()
            } else {
                ContentUnavailableView(
                    "Session unavailable",
                    systemImage: "questionmark.folder",
                    description: Text("We couldn't load this session.")
                )
                .padding()
            }
        }
        .navigationTitle(viewModel.navigationTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if viewModel.session != nil {
                Button("Edit") {
                    viewModel.beginEditing()
                }
            }
        }
        .sheet(isPresented: $viewModel.isEditing) {
            SessionEditView(viewModel: viewModel)
        }
        .task {
            viewModel.load(modelContext: modelContext)
        }
    }
}
