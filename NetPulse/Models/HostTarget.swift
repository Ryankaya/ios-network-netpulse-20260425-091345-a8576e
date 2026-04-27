import Foundation

struct HostTarget: Identifiable, Codable, Equatable {
    let id: UUID
    var host: String
    var port: UInt16
    var label: String

    init(id: UUID = UUID(), host: String, port: UInt16, label: String = "") {
        self.id = id
        self.host = host
        self.port = port
        self.label = label.isEmpty ? "\(host):\(port)" : label
    }

    static let defaults: [HostTarget] = [
        HostTarget(host: "8.8.8.8", port: 53, label: "Google DNS"),
        HostTarget(host: "1.1.1.1", port: 53, label: "Cloudflare DNS"),
        HostTarget(host: "apple.com", port: 443, label: "Apple HTTPS"),
        HostTarget(host: "github.com", port: 443, label: "GitHub HTTPS"),
        HostTarget(host: "api.openai.com", port: 443, label: "OpenAI API"),
    ]
}
