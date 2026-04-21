import Foundation
import SwiftData

@Model
final class Expense {
    var id: UUID
    var title: String
    var amount: Double
    var date: Date
    var category: String

    init(id: UUID = UUID(), title: String, amount: Double, date: Date = .now, category: String = "Otros") {
        self.id = id
        self.title = title
        self.amount = amount
        self.date = date
        self.category = category
    }
}