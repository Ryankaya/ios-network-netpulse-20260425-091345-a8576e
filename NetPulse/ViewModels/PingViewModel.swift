import Foundation
import Network
import Combine

@MainActor
final class PingViewModel: ObservableObject {
    @Published var sessions: [HostPingSession] = []
    @Published var targets: [HostTarget] = HostTarget.defaults
    @Published var isRunningAll: Bool = false
    @Published var addTargetHost: String = ""
    @Published var addTargetPort: String = "443"
    @Published var addTargetLabel: String = ""

    private let connectionQueue = DispatchQueue(label: "com.ryankaya.netpulse.ping", attributes: .concurrent)
    private var runningTasks: [UUID: Task<Void, Never>] = [:]

    func pingTarget(_ target: HostTarget) {
        let sessionIndex = sessions.firstIndex { $0.target.id == target.id }
        if sessionIndex == nil {
            let session = HostPingSession(id: UUID(), target: target, results: [], isRunning: true)
            sessions.append(session)
        } else {
            sessions[sessionIndex!].isRunning = true
        }

        let task = Task {
            await performTCPConnect(target: target)
        }
        runningTasks[target.id] = task
    }

    func pingAll() {
        isRunningAll = true
        for target in targets {
            pingTarget(target)
        }
        Task {
            try? await Task.sleep(nanoseconds: 5_000_000_000)
            await MainActor.run { self.isRunningAll = false }
        }
    }

    func addTarget() {
        guard !addTargetHost.isEmpty, let port = UInt16(addTargetPort) else { return }
        let t = HostTarget(host: addTargetHost.trimmingCharacters(in: .whitespaces),
                           port: port,
                           label: addTargetLabel)
        targets.append(t)
        addTargetHost = ""
        addTargetPort = "443"
        addTargetLabel = ""
    }

    func removeTargets(at offsets: IndexSet) {
        targets.remove(atOffsets: offsets)
    }

    func clearResults(for target: HostTarget) {
        if let idx = sessions.firstIndex(where: { $0.target.id == target.id }) {
            sessions[idx].results.removeAll()
        }
    }

    private func performTCPConnect(target: HostTarget) async {
        let start = Date()
        let host = NWEndpoint.Host(target.host)
        let port = NWEndpoint.Port(integerLiteral: target.port)
        let connection = NWConnection(host: host, port: port, using: .tcp)

        let result: PingResult = await withCheckedContinuation { continuation in
            var didResume = false

            let timeout = DispatchWorkItem {
                guard !didResume else { return }
                didResume = true
                connection.cancel()
                let r = PingResult(id: UUID(), targetID: target.id, timestamp: start,
                                   latencyMs: nil, status: .timeout, errorDescription: "Connection timed out")
                continuation.resume(returning: r)
            }
            connectionQueue.asyncAfter(deadline: .now() + 5, execute: timeout)

            connection.stateUpdateHandler = { state in
                switch state {
                case .ready:
                    guard !didResume else { return }
                    didResume = true
                    timeout.cancel()
                    let ms = Date().timeIntervalSince(start) * 1000
                    connection.cancel()
                    let r = PingResult(id: UUID(), targetID: target.id, timestamp: start,
                                       latencyMs: ms, status: .success, errorDescription: nil)
                    continuation.resume(returning: r)
                case .failed(let err):
                    guard !didResume else { return }
                    didResume = true
                    timeout.cancel()
                    let r = PingResult(id: UUID(), targetID: target.id, timestamp: start,
                                       latencyMs: nil, status: .failed, errorDescription: err.localizedDescription)
                    continuation.resume(returning: r)
                default:
                    break
                }
            }
            connection.start(queue: self.connectionQueue)
        }

        if let idx = sessions.firstIndex(where: { $0.target.id == target.id }) {
            sessions[idx].results.append(result)
            sessions[idx].isRunning = false
        }
        runningTasks.removeValue(forKey: target.id)
    }
}
