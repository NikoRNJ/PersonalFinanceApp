import Foundation
import SwiftData

@Model
final class SavingGoal {
    var id: UUID
    var title: String
    var targetAmount: Double
    var currentAmount: Double
    var iconName: String // SFSymbol name
    
    var progress: Double {
        guard targetAmount > 0 else { return 0 }
        return min(currentAmount / targetAmount, 1.0)
    }

    init(id: UUID = UUID(), title: String, targetAmount: Double, currentAmount: Double = 0, iconName: String = "star.fill") {
        self.id = id
        self.title = title
        self.targetAmount = targetAmount
        self.currentAmount = currentAmount
        self.iconName = iconName
    }
}