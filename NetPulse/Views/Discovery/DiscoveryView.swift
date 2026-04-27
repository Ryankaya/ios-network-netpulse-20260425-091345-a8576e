import SwiftUI

struct DiscoveryView: View {
    @ObservedObject var vm: DiscoveryViewModel
    @State private var showTypeFilter = false

    var body: some View {
        NavigationStack {
            Group {
                if vm.discoveredServices.isEmpty {
                    emptyState
                } else {
                    List(vm.discoveredServices) { service in
                        ServiceRow(service: service)
                    }
                }
            }
            .navigationTitle("Bonjour Discovery")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        if vm.isScanning { vm.stopScanning() }
                        else { vm.startScanning() }
                    } label: {
                        Label(vm.isScanning ? "Stop" : "Scan",
                              systemImage: vm.isScanning ? "stop.circle.fill" : "magnifyingglass.circle.fill")
                    }
                }
                ToolbarItem(placement: .bottomBar) {
                    Button {
                        vm.toggleAdvertising()
                    } label: {
                        Label(vm.isAdvertising ? "Stop Advertising" : "Advertise This Device",
                              systemImage: vm.isAdvertising ? "antenna.radiowaves.left.and.right.slash" : "antenna.radiowaves.left.and.right")
                    }
                    .tint(vm.isAdvertising ? .red : .accentColor)
                }
                ToolbarItem(placement: .bottomBar) {
                    Spacer()
                }
                if !vm.discoveredServices.isEmpty {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Clear", role: .destructive) { vm.clearDiscovered() }
                    }
                }
            }
            .overlay(alignment: .top) {
                if vm.isScanning {
                    scanningBanner
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "network.badge.shield.half.filled")
                .font(.system(size: 56))
                .foregroundStyle(.secondary)
                .symbolEffect(.pulse, isActive: vm.isScanning)

            Text(vm.isScanning ? "Scanning local network…" : "No services discovered")
                .font(.headline)
                .foregroundStyle(.secondary)

            if !vm.isScanning {
                Text("Tap Scan to browse Bonjour services\n(HTTP, SSH, SMB, FTP, AirPlay) on your local network.")
                    .font(.subheadline)
                    .foregroundStyle(.tertiary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var scanningBanner: some View {
        HStack(spacing: 8) {
            ProgressView()
                .controlSize(.small)
            Text("Scanning \(vm.selectedTypes.count) service types…")
                .font(.caption)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(.thinMaterial, in: Capsule())
        .padding(.top, 8)
    }
}
