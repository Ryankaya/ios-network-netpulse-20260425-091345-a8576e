import SwiftUI

struct PingView: View {
    @ObservedObject var vm: PingViewModel
    @State private var showAddSheet = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(vm.targets) { target in
                    let session = vm.sessions.first { $0.target.id == target.id }
                    PingResultRow(
                        session: session ?? HostPingSession(id: UUID(), target: target, results: [], isRunning: false),
                        onPing: { vm.pingTarget(target) },
                        onClear: { vm.clearResults(for: target) }
                    )
                    .listRowInsets(.init(top: 6, leading: 16, bottom: 6, trailing: 16))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                }
                .onDelete(perform: vm.removeTargets)
            }
            .listStyle(.plain)
            .navigationTitle("TCP Ping")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: { showAddSheet = true }) {
                        Image(systemName: "plus")
                    }
                }
                ToolbarItem(placement: .bottomBar) {
                    Button {
                        vm.pingAll()
                    } label: {
                        Label("Ping All", systemImage: "arrow.clockwise.circle.fill")
                            .font(.headline)
                    }
                    .disabled(vm.isRunningAll)
                }
            }
            .sheet(isPresented: $showAddSheet) {
                AddTargetSheet(vm: vm, isPresented: $showAddSheet)
            }
        }
    }
}

private struct AddTargetSheet: View {
    @ObservedObject var vm: PingViewModel
    @Binding var isPresented: Bool

    var body: some View {
        NavigationStack {
            Form {
                Section("Host") {
                    TextField("hostname or IP", text: $vm.addTargetHost)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .keyboardType(.URL)
                    TextField("Port", text: $vm.addTargetPort)
                        .keyboardType(.numberPad)
                }
                Section("Label (optional)") {
                    TextField("e.g. My Server", text: $vm.addTargetLabel)
                }
            }
            .navigationTitle("Add Target")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { isPresented = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        vm.addTarget()
                        isPresented = false
                    }
                    .disabled(vm.addTargetHost.isEmpty || UInt16(vm.addTargetPort) == nil)
                }
            }
        }
        .presentationDetents([.medium])
    }
}
