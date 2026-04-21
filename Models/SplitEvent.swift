import Foundation
import SwiftData

@Model
final class Participant {
    var id: UUID
    var name: String
    var paidAmount: Double
    var owedAmount: Double // Calculate based on split logic
    
    @Relationship(inverse: \SplitEvent.participants)
    var event: SplitEvent?

    init(id: UUID = UUID(), name: String, paidAmount: Double = 0, owedAmount: Double = 0) {
        self.id = id
        self.name = name
        self.paidAmount = paidAmount
        self.owedAmount = owedAmount
    }
}

@Model
final class SplitEvent {
    var id: UUID
    var title: String
    var date: Date
    var totalAmount: Double
    
    @Relationship(deleteRule: .cascade)
    var participants: [Participant] = []

    init(id: UUID = UUID(), title: String, date: Date = .now, totalAmount: Double = 0) {
        self.id = id
        self.title = title
        self.date = date
        self.totalAmount = totalAmount
    }
}