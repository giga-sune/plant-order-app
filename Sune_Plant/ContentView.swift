import SwiftUI

struct ContentView: View {
    @StateObject private var locationHelper = LocationHelper.getInstance()
    @StateObject private var FireDb = FireDbHelper.getInstance()
    
    var body: some View {
        plantList()
            .environmentObject(locationHelper)
            .environmentObject(FireDb)
            .onAppear {
                FireDb.startListening()
            }
    }
}

#Preview {
    ContentView()
}
