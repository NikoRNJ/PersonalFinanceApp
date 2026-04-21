import SwiftUI
import Vision
import VisionKit

@MainActor
class ScannerViewModel: ObservableObject {
    @Published var recognizedText: String = ""
    @Published var isProcessing: Bool = false
    @Published var scannedAmount: Double?
    @Published var showError: Bool = false
    @Published var errorMessage: String = ""

    func processImage(_ image: UIImage) {
        isProcessing = true
        recognizedText = ""
        
        guard let cgImage = image.cgImage else {
            showError(message: "No se pudo procesar la imagen.")
            return
        }
        
        let requestHandler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        
        let request = VNRecognizeTextRequest { [weak self] request, error in
            guard let self = self else { return }
            
            if let error = error {
                Task { @MainActor in
                    self.showError(message: error.localizedDescription)
                }
                return
            }
            
            guard let observations = request.results as? [VNRecognizedTextObservation] else {
                Task { @MainActor in
                    self.showError(message: "No se reconoció texto.")
                }
                return
            }
            
            let text = observations.compactMap { $0.topCandidates(1).first?.string }.joined(separator: "\n")
            
            Task { @MainActor in
                self.recognizedText = text
                self.extractExpenseData(from: text)
                self.isProcessing = false
            }
        }
        
        // Optimize for accuracy
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        
        do {
            try requestHandler.perform([request])
        } catch {
            showError(message: "Error al ejecutar el OCR: \(error.localizedDescription)")
        }
    }
    
    private func extractExpenseData(from text: String) {
        // Expresión regular simple para encontrar el total (ej. $1,200.50 o TOTAL 1200)
        let regexPattern = #"(?i)(?:total|importe|pagar)[\s:$-]*([0-9]{1,3}(?:[.,][0-9]{3})*(?:[.,][0-9]{1,2})?)"#
        
        if let regex = try? NSRegularExpression(pattern: regexPattern),
           let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)) {
            
            if let amountRange = Range(match.range(at: 1), in: text) {
                var amountString = String(text[amountRange])
                amountString = amountString.replacingOccurrences(of: ",", with: "")
                if let amount = Double(amountString) {
                    self.scannedAmount = amount
                    return
                }
            }
        }
        // Fallback or more complex logic can be added here
    }
    
    private func showError(message: String) {
        self.isProcessing = false
        self.errorMessage = message
        self.showError = true
    }
}