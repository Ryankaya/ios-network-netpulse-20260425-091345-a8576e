import SwiftUI

struct ContentView: View {
    @StateObject private var networkPathVM = NetworkPathViewModel()
    @StateObject private var pingVM = PingViewModel()
    @StateObject private var discoveryVM = DiscoveryViewModel()

    var body: some View {
        TabView {
            DashboardView(vm: networkPathVM)
                .tabItem {
                    Label("Status", systemImage: "network")
                }

            PingView(vm: pingVM)
                .tabItem {
                    Label("Ping", systemImage: "arrow.up.arrow.down.circle")
                }

            DiscoveryView(vm: discoveryVM)
                .tabItem {
                    Label("Discovery", systemImage: "binoculars")
                }
        }
    }
}

#Preview {
    ContentView()
}
