import Foundation
import SwiftData

@MainActor
final class SettingsRepository {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func loadSettings() throws -> UserSettings {
        let descriptor = FetchDescriptor<UserSettings>()
        if let settings = try modelContext.fetch(descriptor).first {
            return settings
        }
        let settings = UserSettings()
        modelContext.insert(settings)
        return settings
    }

    func update(_ mutate: (UserSettings) -> Void) throws {
        let settings = try loadSettings()
        mutate(settings)
        if modelContext.hasChanges {
            try modelContext.save()
        }
    }
}
