import SwiftUI
import SwiftData

struct ScannerView: View {
    @StateObject private var viewModel = ScannerViewModel()
    @State private var showingImagePicker = false
    @State private var inputImage: UIImage?
    
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]

    var body: some View {
        NavigationStack {
            VStack {
                if viewModel.isProcessing {
                    ProgressView("Procesando imagen...")
                        .padding()
                } else if let amount = viewModel.scannedAmount {
                    VStack(spacing: 16) {
                        Text("¡Total Encontrado!")
                            .font(.headline)
                            .foregroundColor(.green)
                        
                        Text("$\(String(format: "%.2f", amount))")
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                        
                        Button("Guardar Gasto") {
                            let newExpense = Expense(title: "Compra Escaneada", amount: amount)
                            modelContext.insert(newExpense)
                            viewModel.scannedAmount = nil
                            viewModel.recognizedText = ""
                            inputImage = nil
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                        
                        Button("Cancelar") {
                            viewModel.scannedAmount = nil
                            viewModel.recognizedText = ""
                            inputImage = nil
                        }
                        .foregroundColor(.red)
                    }
                    .padding()
                    .background(RoundedRectangle(cornerRadius: 16).fill(Color(.systemBackground)).shadow(radius: 5))
                    .padding()
                }
                
                List {
                    Section(header: Text("Historial de Gastos")) {
                        ForEach(expenses) { expense in
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(expense.title)
                                        .font(.headline)
                                    Text(expense.date, format: .dateTime.day().month().year())
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                Text("$\(String(format: "%.2f", expense.amount))")
                                    .bold()
                            }
                        }
                        .onDelete(perform: deleteExpenses)
                    }
                }
            }
            .navigationTitle("Escáner")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingImagePicker = true }) {
                        Label("Escanear Boleta", systemImage: "camera.viewfinder")
                    }
                }
            }
            .sheet(isPresented: $showingImagePicker) {
                ImagePicker(image: $inputImage)
            }
            .onChange(of: inputImage) { newImage in
                if let image = newImage {
                    viewModel.processImage(image)
                }
            }
            .alert("Error de Escaneo", isPresented: $viewModel.showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(viewModel.errorMessage)
            }
        }
    }
    
    private func deleteExpenses(offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(expenses[index])
        }
    }
}

// UIImagePickerController Wrapper for SwiftUI
import UIKit

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.presentationMode) var presentationMode

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        // Use .camera on a real device, .photoLibrary for simulator fallback
        picker.sourceType = UIImagePickerController.isSourceTypeAvailable(.camera) ? .camera : .photoLibrary
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: ImagePicker

        init(_ parent: ImagePicker) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let uiImage = info[.originalImage] as? UIImage {
                parent.image = uiImage
            }
            parent.presentationMode.wrappedValue.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.presentationMode.wrappedValue.dismiss()
        }
    }
}