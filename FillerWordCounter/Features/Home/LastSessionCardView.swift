import SwiftUI

struct LastSessionCardView: View {
    var session: Session?

    var body: some View {
        VStack(alignment: .leading) {
            Text("Last session")
                .font(.headline)

            if let session {
                if session.isDemo {
                    Text("Demo")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.thinMaterial, in: .rect(cornerRadius: 8))
                }
                HStack {
                    VStack(alignment: .leading) {
                        Text("FPM")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text(session.fillerPerMinute, format: .number.precision(.fractionLength(1)))
                            .font(.title3)
                            .bold()
                    }
                    Spacer()
                    VStack(alignment: .leading) {
                        Text("Total")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text(session.totalFillers, format: .number)
                            .font(.title3)
                            .bold()
                    }
                }

                if let topFiller = session.topFillerName {
                    Text("Top filler: \(topFiller)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    Text("Top filler: —")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            } else {
                Text("Run your first session to see stats here.")
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(.thinMaterial, in: .rect(cornerRadius: 16))
    }
}
