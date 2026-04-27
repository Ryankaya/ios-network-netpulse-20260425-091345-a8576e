import SwiftUI

struct DashboardView: View {
    @ObservedObject var vm: NetworkPathViewModel
    @State private var animatePulse = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    if let snapshot = vm.currentSnapshot {
                        NetworkStatusCard(snapshot: snapshot)
                            .padding(.horizontal)
                    } else {
                        idleCard
                    }

                    if !vm.history.isEmpty {
                        historySection
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Network Status")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        if vm.isMonitoring { vm.stopMonitoring() }
                        else { vm.startMonitoring() }
                    } label: {
                        Label(vm.isMonitoring ? "Stop" : "Monitor",
                              systemImage: vm.isMonitoring ? "stop.circle.fill" : "play.circle.fill")
                    }
                }
                if !vm.history.isEmpty {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Clear") { vm.clearHistory() }
                            .foregroundStyle(.red)
                    }
                }
            }
        }
        .onAppear { vm.startMonitoring() }
    }

    private var idleCard: some View {
        VStack(spacing: 16) {
            Image(systemName: "network")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
                .symbolEffect(.pulse, isActive: vm.isMonitoring)
            Text(vm.isMonitoring ? "Waiting for network data…" : "Tap Monitor to start")
                .font(.headline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(32)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Path History")
                .font(.headline)
                .padding(.horizontal)

            ForEach(vm.history.prefix(20)) { snapshot in
                HStack(spacing: 12) {
                    Image(systemName: snapshot.interface.systemImage)
                        .frame(width: 24)
                        .foregroundStyle(snapshot.isConnected ? .green : .red)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(snapshot.interface.rawValue)
                            .font(.subheadline.bold())
                        Text(snapshot.timestamp, style: .time)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text(snapshot.isConnected ? "Connected" : "Offline")
                        .font(.caption.bold())
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(snapshot.isConnected ? Color.green.opacity(0.15) : Color.red.opacity(0.15),
                                    in: Capsule())
                        .foregroundStyle(snapshot.isConnected ? .green : .red)
                }
                .padding(.horizontal)
            }
        }
    }
}
