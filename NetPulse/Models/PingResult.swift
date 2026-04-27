import Foundation

enum PingStatus: String, Codable {
    case success
    case timeout
    case failed
    case running

    var systemImage: String {
        switch self {
        case .success: return "checkmark.circle.fill"
        case .timeout: return "clock.badge.xmark.fill"
        case .failed: return "xmark.circle.fill"
        case .running: return "arrow.triangle.2.circlepath.circle.fill"
        }
    }
}

struct PingResult: Identifiable, Codable {
    let id: UUID
    let targetID: UUID
    let timestamp: Date
    let latencyMs: Double?
    let status: PingStatus
    let errorDescription: String?

    var qualityColor: String {
        guard status == .success, let ms = latencyMs else { return "red" }
        if ms < 50 { return "green" }
        if ms < 150 { return "yellow" }
        return "orange"
    }

    var latencyDisplay: String {
        guard let ms = latencyMs else {
            return status == .timeout ? "Timeout" : "Error"
        }
        return String(format: "%.1f ms", ms)
    }
}

struct HostPingSession: Identifiable {
    let id: UUID
    let target: HostTarget
    var results: [PingResult]
    var isRunning: Bool

    var averageLatency: Double? {
        let successful = results.filter { $0.status == .success }.compactMap { $0.latencyMs }
        guard !successful.isEmpty else { return nil }
        return successful.reduce(0, +) / Double(successful.count)
    }

    var successRate: Double {
        guard !results.isEmpty else { return 0 }
        let success = results.filter { $0.status == .success }.count
        return Double(success) / Double(results.count) * 100
    }

    var lastResult: PingResult? { results.last }
}
