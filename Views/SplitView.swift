import SwiftUI

struct SplitView: View {
    @StateObject private var viewModel = SplitViewModel()
    @State private var newName = ""
    @State private var newAmount = ""

    var body: some View {
        NavigationStack {
            VStack {
                Form {
                    Section(header: Text("Añadir Participante")) {
                        HStack {
                            TextField("Nombre", text: $newName)
                            TextField("Pagó ($)", text: $newAmount)
                                .keyboardType(.decimalPad)
                            
                            Button(action: {
                                if let amount = Double(newAmount), !newName.isEmpty {
                                    viewModel.addParticipant(name: newName, paid: amount)
                                    newName = ""
                                    newAmount = ""
                                }
                            }) {
                                Image(systemName: "plus.circle.fill")
                                    .foregroundColor(.blue)
                                    .font(.title2)
                            }
                        }
                    }
                    
                    if !viewModel.participants.isEmpty {
                        Section(header: Text("Participantes")) {
                            ForEach(viewModel.participants) { participant in
                                HStack {
                                    Text(participant.name)
                                    Spacer()
                                    Text("Pagó: $\(String(format: "%.2f", participant.paidAmount))")
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        
                        Section(header: Text("Resumen de Deudas")) {
                            ForEach(viewModel.balances, id: \.self) { balance in
                                Text(balance)
                                    .font(.callout)
                            }
                            
                            if !viewModel.balances.isEmpty {
                                ShareLink(item: viewModel.generateReport()) {
                                    Label("Compartir Resumen", systemImage: "square.and.arrow.up")
                                }
                                .padding(.top, 4)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Split de Gastos")
        }
    }
}