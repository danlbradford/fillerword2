import SwiftUI

struct RecentSessionRowView: View {
    var session: Session

    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(session.startedAt, format: .dateTime.weekday(.abbreviated).month(.abbreviated).day().hour().minute())
                    .font(.subheadline)
                Text(Duration.seconds(session.durationSeconds), format: .time(pattern: .minuteSecond))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                if session.isDemo {
                    Text("Demo")
                        .font(.caption)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(.thinMaterial, in: .rect(cornerRadius: 6))
                }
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
    }
}
