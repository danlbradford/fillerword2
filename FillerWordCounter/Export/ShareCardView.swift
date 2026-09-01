import SwiftUI

struct ShareCardView: View {
    var summary: SessionSummary

    var body: some View {
        VStack(alignment: .leading) {
            Text("Filler Word Counter")
                .font(.headline)
            Text(summary.sessionName ?? "Session")
                .font(.title2)
                .bold()

            HStack {
                VStack(alignment: .leading) {
                    Text("FPM")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(summary.fillerPerMinute, format: .number.precision(.fractionLength(1)))
                        .font(.title)
                        .bold()
                }
                Spacer()
                VStack(alignment: .leading) {
                    Text("Total")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(summary.totalFillers, format: .number)
                        .font(.title)
                        .bold()
                }
            }

            if let top = summary.topFillers.first {
                Text("Top filler: \(top.phrase)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Text("On-device only")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(.background)
    }
}
