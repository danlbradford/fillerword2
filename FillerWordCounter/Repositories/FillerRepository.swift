import Foundation
import SwiftData

@MainActor
final class FillerRepository {
    private let modelContext: ModelContext
    private let normalizer: TokenNormalizer

    private let defaultPhrases = [
        "um",
        "uh",
        "erm",
        "ah",
        "hmm",
        "mm",
        "uhm",
    ]

    private let ambiguousPhrases = [
        "like",
        "so",
        "you know",
        "i mean",
        "kind of",
        "sort of",
        "actually",
        "basically",
    ]

    init(modelContext: ModelContext, normalizer: TokenNormalizer = TokenNormalizer()) {
        self.modelContext = modelContext
        self.normalizer = normalizer
    }

    func seedDefaultsIfNeeded() throws {
        let descriptor = FetchDescriptor<Filler>()
        let count = try modelContext.fetchCount(descriptor)
        guard count == 0 else {
            return
        }

        for phrase in defaultPhrases {
            let filler = Filler()
            filler.phrase = normalizer.normalize(phrase)
            filler.isAmbiguous = false
            filler.isEnabled = true
            filler.isCustom = false
            filler.createdAt = Date()
            modelContext.insert(filler)
        }

        for phrase in ambiguousPhrases {
            let filler = Filler()
            filler.phrase = normalizer.normalize(phrase)
            filler.isAmbiguous = true
            filler.isEnabled = false
            filler.isCustom = false
            filler.createdAt = Date()
            modelContext.insert(filler)
        }
    }

    func fetchAll() throws -> [Filler] {
        let descriptor = FetchDescriptor<Filler>(
            sortBy: [SortDescriptor(\Filler.phrase, order: .forward)]
        )
        return try modelContext.fetch(descriptor)
    }

    func fetchEnabledPhrases() throws -> [String] {
        let descriptor = FetchDescriptor<Filler>(
            predicate: #Predicate { filler in
                filler.isEnabled == true
            }
        )
        return try modelContext.fetch(descriptor).map { $0.phrase }
    }

    func upsertCustomFiller(phrase: String, isAmbiguous: Bool = false) throws -> Filler {
        let normalized = normalizer.normalize(phrase)
        let descriptor = FetchDescriptor<Filler>(
            predicate: #Predicate { filler in
                filler.phrase == normalized
            }
        )
        if let existing = try modelContext.fetch(descriptor).first {
            existing.isCustom = true
            existing.isAmbiguous = isAmbiguous
            return existing
        }

        let filler = Filler()
        filler.phrase = normalized
        filler.isAmbiguous = isAmbiguous
        filler.isEnabled = true
        filler.isCustom = true
        filler.createdAt = Date()
        modelContext.insert(filler)
        return filler
    }

    func setEnabled(_ filler: Filler, isEnabled: Bool) {
        filler.isEnabled = isEnabled
    }

    func save() throws {
        if modelContext.hasChanges {
            try modelContext.save()
        }
    }
}
