import Foundation
import SwiftData

@MainActor
class SplitViewModel: ObservableObject {
    @Published var participants: [Participant] = []
    @Published var balances: [String] = []

    func addParticipant(name: String, paid: Double) {
        let newParticipant = Participant(name: name, paidAmount: paid)
        participants.append(newParticipant)
        calculateSplit()
    }
    
    func calculateSplit() {
        guard !participants.isEmpty else {
            balances = []
            return
        }
        
        let totalPaid = participants.reduce(0) { $0 + $1.paidAmount }
        let equalShare = totalPaid / Double(participants.count)
        
        var debtors: [(String, Double)] = []
        var creditors: [(String, Double)] = []
        
        for participant in participants {
            participant.owedAmount = equalShare - participant.paidAmount
            if participant.owedAmount > 0 {
                debtors.append((participant.name, participant.owedAmount))
            } else if participant.owedAmount < 0 {
                creditors.append((participant.name, -participant.owedAmount))
            }
        }
        
        // Simple greedy algorithm for settling debts
        balances.removeAll()
        var d = 0
        var c = 0
        
        while d < debtors.count && c < creditors.count {
            let debtor = debtors[d]
            let creditor = creditors[c]
            
            let amount = min(debtor.1, creditor.1)
            balances.append("\(debtor.0) debe pagar $\(String(format: "%.2f", amount)) a \(creditor.0)")
            
            debtors[d].1 -= amount
            creditors[c].1 -= amount
            
            if debtors[d].1 < 0.01 { d += 1 }
            if creditors[c].1 < 0.01 { c += 1 }
        }
    }
    
    func generateReport() -> String {
        var report = "📝 Resumen de Gastos\n\n"
        let total = participants.reduce(0) { $0 + $1.paidAmount }
        report += "Total Gastado: $\(String(format: "%.2f", total))\n"
        report += "Cuota por persona: $\(String(format: "%.2f", total / Double(participants.count)))\n\n"
        
        report += "👉 Quién debe a quién:\n"
        for balance in balances {
            report += "- \(balance)\n"
        }
        return report
    }
}