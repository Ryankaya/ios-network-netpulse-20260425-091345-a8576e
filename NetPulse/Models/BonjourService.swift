import Foundation
import Network

struct BonjourService: Identifiable, Equatable {
    let id: UUID
    let name: String
    let type: String
    let domain: String
    let endpoint: NWEndpoint
    var resolvedHost: String?
    var resolvedPort: UInt16?
    let discoveredAt: Date

    static func == (lhs: BonjourService, rhs: BonjourService) -> Bool {
        lhs.id == rhs.id
    }

    var displayName: String {
        name.isEmpty ? type : name
    }

    var serviceTypeLabel: String {
        type
            .replacingOccurrences(of: "._tcp", with: "")
            .replacingOccurrences(of: "_", with: "")
            .uppercased()
    }

    var systemImage: String {
        let t = type.lowercased()
        if t.contains("http") { return "globe" }
        if t.contains("ssh") { return "terminal" }
        if t.contains("smb") || t.contains("afp") { return "externaldrive.connected.to.line.below" }
        if t.contains("ftp") { return "arrow.up.arrow.down" }
        if t.contains("netpulse") { return "antenna.radiowaves.left.and.right" }
        if t.contains("raop") || t.contains("airplay") { return "airplayvideo" }
        return "network"
    }
}

enum BonjourServiceType: String, CaseIterable {
    case http = "_http._tcp"
    case ssh = "_ssh._tcp"
    case smb = "_smb._tcp"
    case ftp = "_ftp._tcp"
    case netpulse = "_netpulse._tcp"
    case airplay = "_airplay._tcp"
    case raop = "_raop._tcp"

    var displayName: String {
        switch self {
        case .http: return "HTTP"
        case .ssh: return "SSH"
        case .smb: return "SMB"
        case .ftp: return "FTP"
        case .netpulse: return "NetPulse"
        case .airplay: return "AirPlay"
        case .raop: return "AirPlay Audio"
        }
    }
}
