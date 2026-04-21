import SwiftUI
import SwiftData

struct GoalsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var goals: [SavingGoal]
    
    @State private var showingAddGoal = false
    @State private var newGoalTitle = ""
    @State private var newGoalTarget = ""

    var body: some View {
        NavigationStack {
            List {
                ForEach(goals) { goal in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: goal.iconName)
                                .foregroundColor(.blue)
                            Text(goal.title)
                                .font(.headline)
                            Spacer()
                            Text("$\(String(format: "%.0f", goal.currentAmount)) / $\(String(format: "%.0f", goal.targetAmount))")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        
                        ProgressView(value: goal.progress)
                            .tint(.blue)
                            .scaleEffect(x: 1, y: 2, anchor: .center)
                            .padding(.vertical, 4)
                        
                        HStack {
                            Button("Añadir $50") {
                                addProgress(to: goal, amount: 50)
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                            
                            Spacer()
                            
                            Text("\(Int(goal.progress * 100))%")
                                .font(.caption)
                                .bold()
                        }
                    }
                    .padding(.vertical, 8)
                }
                .onDelete(perform: deleteGoals)
            }
            .navigationTitle("Metas de Ahorro")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddGoal = true }) {
                        Label("Añadir Meta", systemImage: "plus")
                    }
                }
            }
            .alert("Nueva Meta", isPresented: $showingAddGoal) {
                TextField("Título (ej. Cámara)", text: $newGoalTitle)
                TextField("Objetivo ($)", text: $newGoalTarget)
                    .keyboardType(.decimalPad)
                Button("Cancelar", role: .cancel) {
                    newGoalTitle = ""
                    newGoalTarget = ""
                }
                Button("Guardar") {
                    addGoal()
                }
            }
        }
    }
    
    private func addProgress(to goal: SavingGoal, amount: Double) {
        withAnimation {
            goal.currentAmount += amount
        }
    }

    private func addGoal() {
        guard let target = Double(newGoalTarget), !newGoalTitle.isEmpty else { return }
        let newGoal = SavingGoal(title: newGoalTitle, targetAmount: target)
        modelContext.insert(newGoal)
        newGoalTitle = ""
        newGoalTarget = ""
    }

    private func deleteGoals(offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(goals[index])
        }
    }
}