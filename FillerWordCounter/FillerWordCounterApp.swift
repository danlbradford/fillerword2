import SwiftData
import SwiftUI

@main
struct FillerWordCounterApp: App {
    @State private var appModel = AppModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(appModel)
        }
        .modelContainer(for: [
            Session.self,
            Run.self,
            Occurrence.self,
            Filler.self,
            SessionTag.self,
            Goal.self,
            UserStats.self,
            UserSettings.self,
        ])
    }
}
