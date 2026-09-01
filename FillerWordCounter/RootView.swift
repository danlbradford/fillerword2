import SwiftUI

struct RootView: View {
    @State private var path: [AppRoute] = []

    var body: some View {
        NavigationStack(path: $path) {
            HomeView(onStartSession: startLiveSession, onShowHistory: showHistory)
                .navigationTitle("Filler Word Counter")
                .navigationDestination(for: AppRoute.self) { route in
                    switch route {
                    case .liveSession:
                        LiveSessionView()
                    case .history:
                        HistoryView()
                    case let .sessionDetail(sessionID):
                        SessionDetailView(sessionID: sessionID)
                    case .trends:
                        TrendsView()
                    }
                }
        }
    }

    private func startLiveSession() {
        path.append(.liveSession)
    }

    private func showHistory() {
        path.append(.history)
    }
}
