import Network
import Foundation

enum NetworkInterface: String, Codable, CaseIterable {
    case wifi = "Wi-Fi"
    case cellular = "Cellular"
    case wiredEthernet = "Ethernet"
    case loopback = "Loopback"
    case other = "Other"
    case unavailable = "Unavailable"

    var systemImage: String {
        switch self {
        case .wifi: return "wifi"
        case .cellular: return "antenna.radiowaves.left.and.right"
        case .wiredEthernet: return "cable.connector"
        case .loopback: return "arrow.triangle.2.circlepath"
        case .other: return "network"
        case .unavailable: return "wifi.slash"
        }
    }

    var color: String {
        switch self {
        case .wifi: return "blue"
        case .cellular: return "green"
        case .wiredEthernet: return "orange"
        case .loopback: return "purple"
        case .other: return "gray"
        case .unavailable: return "red"
        }
    }
}

struct NetworkPathSnapshot: Identifiable, Codable {
    let id: UUID
    let timestamp: Date
    let status: String
    let interface: NetworkInterface
    let isExpensive: Bool
    let isConstrained: Bool
    let supportsIPv4: Bool
    let supportsIPv6: Bool
    let availableInterfaces: [String]

    var isConnected: Bool { status == "satisfied" }

    init(from path: NWPath) {
        self.id = UUID()
        self.timestamp = Date()

        switch path.status {
        case .satisfied: self.status = "satisfied"
        case .unsatisfied: self.status = "unsatisfied"
        case .requiresConnection: self.status = "requiresConnection"
        @unknown default: self.status = "unknown"
        }

        if path.usesInterfaceType(.wifi) {
            self.interface = .wifi
        } else if path.usesInterfaceType(.cellular) {
            self.interface = .cellular
        } else if path.usesInterfaceType(.wiredEthernet) {
            self.interface = .wiredEthernet
        } else if path.usesInterfaceType(.loopback) {
            self.interface = .loopback
        } else if path.status == .unsatisfied {
            self.interface = .unavailable
        } else {
            self.interface = .other
        }

        self.isExpensive = path.isExpensive
        self.isConstrained = path.isConstrained
        self.supportsIPv4 = path.supportsIPv4
        self.supportsIPv6 = path.supportsIPv6
        self.availableInterfaces = path.availableInterfaces.map { $0.name }
    }
}
