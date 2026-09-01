import Foundation

struct SessionUIState: Sendable {
    var title: String
    var subtitle: String?
    var primaryActionTitle: String
    var isPrimaryActionEnabled: Bool
    var secondaryActionTitle: String?
    var isSecondaryActionEnabled: Bool
    var banner: String?
}
