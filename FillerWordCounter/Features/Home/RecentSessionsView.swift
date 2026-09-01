import SwiftUI

struct RecentSessionsView: View {
    var sessions: [Session]
    var seeAllAction: () -> Void

    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Text("Recent sessions")
                    .font(.headline)
                Spacer()
                Button("See all", action: seeAllAction)
                    .font(.subheadline)
            }

            if sessions.isEmpty {
                Text("No sessions yet.")
                    .foregroundStyle(.secondary)
            } else {
                VStack {
                    ForEach(sessions, id: \Session.id) { session in
                        RecentSessionRowView(session: session)
                    }
                }
            }
        }
        .padding()
        .background(.thinMaterial, in: .rect(cornerRadius: 16))
    }
}
