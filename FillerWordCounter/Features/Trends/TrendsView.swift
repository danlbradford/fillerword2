import Charts
import SwiftData
import SwiftUI

struct TrendsView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = TrendsViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {
                HStack {
                    Text("Trends")
                        .font(.title2)
                        .bold()
                    Spacer()
                }

                Picker("Range", selection: $viewModel.range) {
                    ForEach(TrendsRangePreset.allCases, id: \.self) { preset in
                        Text(preset.label).tag(preset)
                    }
                }
                .pickerStyle(.segmented)

                Picker("Metric", selection: $viewModel.metric) {
                    ForEach(TrendsMetric.allCases, id: \.self) { metric in
                        Text(metric.label).tag(metric)
                    }
                }
                .pickerStyle(.segmented)

                if viewModel.points.isEmpty {
                    ContentUnavailableView(
                        "No trend data",
                        systemImage: "chart.line.uptrend.xyaxis",
                        description: Text("Record more sessions to see trends.")
                    )
                } else {
                    Chart(viewModel.points) { point in
                        AreaMark(
                            x: .value("Date", point.date),
                            y: .value("Value", point.value)
                        )
                        .foregroundStyle(.blue.opacity(0.2))

                        LineMark(
                            x: .value("Date", point.date),
                            y: .value("Value", point.value)
                        )
                        .foregroundStyle(.blue)
                    }
                    .frame(minHeight: 180)
                }

                if viewModel.showHeatmap {
                    VStack(alignment: .leading) {
                        Text("Calendar")
                            .font(.headline)
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7)) {
                            ForEach(viewModel.heatmapCells) { cell in
                                Rectangle()
                                    .fill(heatmapColor(for: cell.level))
                                    .aspectRatio(1, contentMode: .fit)
                                    .clipShape(.rect(cornerRadius: 2))
                                    .accessibilityLabel(cell.date, format: .dateTime.month().day())
                                    .accessibilityValue(Text(cell.value, format: .number))
                            }
                        }

                        HStack {
                            Text("Less")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Spacer()
                            HStack {
                                ForEach(0..<4, id: \.self) { level in
                                    Rectangle()
                                        .fill(heatmapColor(for: level))
                                        .frame(minWidth: 12, minHeight: 12)
                                        .clipShape(.rect(cornerRadius: 3))
                                }
                            }
                            Spacer()
                            Text("More")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .padding()
        }
        .scrollIndicators(.hidden)
        .navigationTitle("Trends")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            viewModel.refresh(modelContext: modelContext)
        }
        .onChange(of: viewModel.range) { _, _ in
            viewModel.refresh(modelContext: modelContext)
        }
        .onChange(of: viewModel.metric) { _, _ in
            viewModel.refresh(modelContext: modelContext)
        }
    }

    private func heatmapColor(for level: Int) -> Color {
        switch level {
        case 1:
            Color.green.opacity(0.3)
        case 2:
            Color.green.opacity(0.6)
        case 3:
            Color.green
        default:
            Color.secondary.opacity(0.1)
        }
    }
}
