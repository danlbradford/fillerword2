import Observation

@MainActor
@Observable
final class AppModel {
    var hasOnboarded: Bool = false
}
