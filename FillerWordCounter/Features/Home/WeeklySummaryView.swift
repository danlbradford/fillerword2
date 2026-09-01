import SwiftUI

struct WeeklySummaryView: View {
    var weeklyAverageFPM: Double?
    var currentStreak: Int?

    var body: some View {
        VStack(alignment: .leading) {
            Text("This week")
                .font(.headline)

            HStack {
                VStack(alignment: .leading) {
                    Text("Average FPM")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    if let weeklyAverageFPM {
                        Text(weeklyAverageFPM, format: .number.precision(.fractionLength(1)))
                            .font(.title3)
                            .bold()
                    } else {
                        Text("—")
                            .font(.title3)
                            .bold()
                    }
                }
                Spacer()
                VStack(alignment: .leading) {
                    Text("Streak")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    if let currentStreak {
                        Text(currentStreak, format: .number)
                            .font(.title3)
                            .bold()
                    } else {
                        Text("—")
                            .font(.title3)
                            .bold()
                    }
                }
            }
        }
        .padding()
        .background(.thinMaterial, in: .rect(cornerRadius: 16))
    }
}
