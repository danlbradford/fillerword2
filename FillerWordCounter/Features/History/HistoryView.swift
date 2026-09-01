import SwiftData
import SwiftUI

struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = HistoryViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {
                Picker("Date range", selection: $viewModel.selectedPreset) {
                    ForEach(HistoryDateRangePreset.allCases, id: \.self) { preset in
                        Text(preset.label).tag(preset)
                    }
                }
                .pickerStyle(.segmented)

                if viewModel.selectedPreset == .custom {
                    DatePicker("Start date", selection: $viewModel.customStartDate, displayedComponents: .date)
                    DatePicker("End date", selection: $viewModel.customEndDate, displayedComponents: .date)
                }

                if !viewModel.tags.isEmpty {
                    Picker("Tag", selection: $viewModel.selectedTagID) {
                        Text("All tags").tag(UUID?.none)
                        ForEach(viewModel.tags, id: \.id) { tag in
                            Text(tag.name).tag(Optional(tag.id))
                        }
                    }
                    .pickerStyle(.menu)
                }

                if viewModel.sessions.isEmpty {
                    ContentUnavailableView(
                        viewModel.hasActiveFilters ? "No sessions match your filters" : "No sessions yet",
                        systemImage: "clock",
                        description: Text(viewModel.hasActiveFilters
                            ? "Try clearing filters to see more sessions."
                            : "Start a session to build your history.")
                    )

                    if viewModel.hasActiveFilters {
                        Button("Clear filters", systemImage: "xmark.circle") {
                            viewModel.clearFilters()
                            viewModel.refresh(modelContext: modelContext)
                        }
                        .buttonStyle(.bordered)
                    }
                } else {
                    LazyVStack {
                        ForEach(viewModel.sessions, id: \.id) { session in
                            NavigationLink(value: AppRoute.sessionDetail(sessionID: session.id)) {
                                HistorySessionRowView(session: session)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding()
        }
        .scrollIndicators(.hidden)
        .navigationTitle("History")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            NavigationLink(value: AppRoute.trends) {
                Label("Trends", systemImage: "chart.line.uptrend.xyaxis")
            }
        }
        .task {
            viewModel.refresh(modelContext: modelContext)
        }
        .onChange(of: viewModel.selectedPreset) { _, _ in
            viewModel.refresh(modelContext: modelContext)
        }
        .onChange(of: viewModel.selectedTagID) { _, _ in
            viewModel.refresh(modelContext: modelContext)
        }
        .onChange(of: viewModel.customStartDate) { _, _ in
            if viewModel.selectedPreset == .custom {
                viewModel.refresh(modelContext: modelContext)
            }
        }
        .onChange(of: viewModel.customEndDate) { _, _ in
            if viewModel.selectedPreset == .custom {
                viewModel.refresh(modelContext: modelContext)
            }
        }
    }
}
