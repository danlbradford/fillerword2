import SwiftData
import SwiftUI

struct HomeView: View {
    let onStartSession: () -> Void
    let onShowHistory: () -> Void

    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = HomeViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {
                Text("Welcome back")
                    .font(.title2)
                    .bold()

                Button("Start Session", systemImage: "mic.fill") {
                    viewModel.startSession()
                    onStartSession()
                }
                .buttonStyle(.borderedProminent)
                if viewModel.recentSessions.isEmpty {
                    Button("Try Demo", systemImage: "sparkles") {
                        viewModel.startDemoSession(modelContext: modelContext)
                    }
                    .buttonStyle(.bordered)
                }

                LastSessionCardView(session: viewModel.latestSession)
                WeeklySummaryView(
                    weeklyAverageFPM: viewModel.weeklyAverageFPM,
                    currentStreak: viewModel.currentStreak
                )
                RecentSessionsView(sessions: viewModel.recentSessions, seeAllAction: onShowHistory)
            }
            .padding()
        }
        .scrollIndicators(.hidden)
        .task {
            viewModel.refresh(modelContext: modelContext)
        }
    }
}
