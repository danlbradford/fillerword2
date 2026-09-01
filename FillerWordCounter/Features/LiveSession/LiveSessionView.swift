import Foundation
import SwiftData
import SwiftUI

struct LiveSessionView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = LiveSessionViewModel()

    var body: some View {
        let distractionBinding = Binding(
            get: { viewModel.isDistractionLockEnabled },
            set: { viewModel.setDistractionLockEnabled($0) }
        )

        VStack {
            HStack(alignment: .top) {
                VStack(alignment: .leading) {
                    Text(viewModel.elapsed, format: .time(pattern: .minuteSecond))
                        .font(.title2)
                        .monospacedDigit()
                    Text(viewModel.statusText)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    if let subtitle = viewModel.output.uiState.subtitle {
                        Text(subtitle)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
            }

            if let banner = viewModel.bannerText {
                Text(banner)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            if viewModel.output.phase == .finalizing {
                ProgressView()
            }

            if let qualityMessage = viewModel.qualityMessage {
                Label(qualityMessage, systemImage: viewModel.qualitySymbol)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)
                    .padding(.vertical)
                    .background(.thinMaterial)
                    .clipShape(.rect(cornerRadius: 12))
            }

            Spacer()

            VStack {
                Text("Total fillers")
                    .font(.headline)
                    .foregroundStyle(.secondary)
                Text(viewModel.output.totalFillers, format: .number)
                    .font(.largeTitle)
                    .bold()
                    .contentTransition(.numericText())
                    .animation(.easeInOut(duration: 0.2), value: viewModel.output.totalFillers)
            }

            Spacer()

            ZStack {
                VStack(alignment: .leading) {
                    Text("Top offenders")
                        .font(.headline)
                    ForEach(viewModel.displayOffenders) { offender in
                        HStack {
                            Text(offender.phrase)
                                .font(.body)
                            Spacer()
                            Text(offender.count, format: .number)
                                .font(.body)
                                .monospacedDigit()
                                .contentTransition(.numericText())
                                .animation(.easeInOut(duration: 0.2), value: offender.count)
                        }
                    }
                }
                .opacity(viewModel.isDistractionLockEnabled ? 0 : 1)
                .accessibilityHidden(viewModel.isDistractionLockEnabled)

                if viewModel.isDistractionLockEnabled {
                    Text("Breakdown hidden")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Toggle("Distraction lock", isOn: distractionBinding)

            HStack {
                Button(viewModel.primaryActionTitle, systemImage: viewModel.primaryActionSymbol) {
                    viewModel.handlePrimaryAction()
                }
                .buttonStyle(.borderedProminent)
                .disabled(!viewModel.primaryActionEnabled)

                if let secondaryTitle = viewModel.secondaryActionTitle {
                    Button(secondaryTitle, systemImage: viewModel.secondaryActionSymbol) {
                        viewModel.handleSecondaryAction()
                    }
                    .buttonStyle(.bordered)
                    .disabled(!viewModel.secondaryActionEnabled)
                }
            }

            Label(viewModel.listeningIndicatorText, systemImage: viewModel.listeningIndicatorSymbol)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding()
        .navigationTitle("Live Session")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            viewModel.configure(modelContext: modelContext)
            viewModel.onAppear()
        }
        .onDisappear {
            viewModel.onDisappear()
        }
    }
}
