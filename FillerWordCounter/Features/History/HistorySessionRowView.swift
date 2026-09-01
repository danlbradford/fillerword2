import SwiftUI

struct HistorySessionRowView: View {
    var session: Session

    var body: some View {
        VStack(alignment: .leading) {
            HStack(alignment: .top) {
                VStack(alignment: .leading) {
                    Text(session.startedAt, format: .dateTime.weekday(.abbreviated).month(.abbreviated).day().hour().minute())
                        .font(.subheadline)
                    Text(Duration.seconds(session.durationSeconds), format: .time(pattern: .minuteSecond))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text(session.fillerPerMinute, format: .number.precision(.fractionLength(1)))
                        .font(.subheadline)
                        .bold()
                    Text("FPM")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            HStack {
                Text("Total: \(session.totalFillers)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Spacer()
                if let topFiller = session.topFillerName {
                    Text("Top: \(topFiller)")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } else {
                    Text("Top: None")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            if session.isDemo {
                Label("Demo", systemImage: "sparkles")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(.thinMaterial, in: .rect(cornerRadius: 16))
    }
}
