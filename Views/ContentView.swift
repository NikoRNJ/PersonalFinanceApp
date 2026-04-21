import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            ScannerView()
                .tabItem {
                    Label("Escanear", systemImage: "doc.text.viewfinder")
                }
            
            GoalsView()
                .tabItem {
                    Label("Metas", systemImage: "star.circle.fill")
                }
            
            SplitView()
                .tabItem {
                    Label("Split", systemImage: "person.2.fill")
                }
        }
    }
}

#Preview {
    ContentView()
}