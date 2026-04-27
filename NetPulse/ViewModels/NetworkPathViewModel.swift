import Foundation
import Network
import Combine

@MainActor
final class NetworkPathViewModel: ObservableObject {
    @Published var currentSnapshot: NetworkPathSnapshot?
    @Published var history: [NetworkPathSnapshot] = []
    @Published var isMonitoring: Bool = false

    private var monitor: NWPathMonitor?
    private let monitorQueue = DispatchQueue(label: "com.ryankaya.netpulse.pathmonitor")
    private let maxHistory = 50

    func startMonitoring() {
        guard !isMonitoring else { return }
        isMonitoring = true
        let m = NWPathMonitor()
        self.monitor = m
        m.pathUpdateHandler = { [weak self] path in
            Task { @MainActor in
                let snapshot = NetworkPathSnapshot(from: path)
                self?.currentSnapshot = snapshot
                self?.history.insert(snapshot, at: 0)
                if let count = self?.history.count, count > (self?.maxHistory ?? 50) {
                    self?.history = Array(self?.history.prefix(self?.maxHistory ?? 50) ?? [])
                }
            }
        }
        m.start(queue: monitorQueue)
    }

    func stopMonitoring() {
        monitor?.cancel()
        monitor = nil
        isMonitoring = false
    }

    func clearHistory() {
        history.removeAll()
    }
}
