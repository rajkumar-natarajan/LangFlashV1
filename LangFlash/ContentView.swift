import SwiftUI

struct ContentView: View {
    @StateObject private var appModel = AppModel()
    
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Home")
                }
            
            ProgressView()
                .tabItem {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                    Text("Progress")
                }
            
            SettingsView()
                .tabItem {
                    Image(systemName: "gear")
                    Text("Settings")
                }
        }
        .environmentObject(appModel)
        .onAppear {
            appModel.loadData()
        }
    }
}

#Preview {
    ContentView()
}
