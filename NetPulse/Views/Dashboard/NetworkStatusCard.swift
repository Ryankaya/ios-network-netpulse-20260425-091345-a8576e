import SwiftUI

struct NetworkStatusCard: View {
    let snapshot: NetworkPathSnapshot

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                interfaceIcon
                VStack(alignment: .leading, spacing: 4) {
                    Text(snapshot.interface.rawValue)
                        .font(.title2.bold())
                    Text(snapshot.isConnected ? "Connected" : "Disconnected")
                        .font(.subheadline)
                        .foregroundStyle(snapshot.isConnected ? .green : .red)
                }
                Spacer()
                statusPulse
            }

            Divider()

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                PropertyBadge(label: "Expensive", value: snapshot.isExpensive, systemImage: "dollarsign.circle")
                PropertyBadge(label: "Constrained", value: snapshot.isConstrained, systemImage: "exclamationmark.octagon")
                PropertyBadge(label: "IPv4", value: snapshot.supportsIPv4, systemImage: "4.circle")
                PropertyBadge(label: "IPv6", value: snapshot.supportsIPv6, systemImage: "6.circle")
            }

            if !snapshot.availableInterfaces.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Interfaces")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(snapshot.availableInterfaces.joined(separator: ", "))
                        .font(.caption.monospaced())
                        .foregroundStyle(.primary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private var interfaceIcon: some View {
        Image(systemName: snapshot.interface.systemImage)
            .font(.system(size: 36))
            .foregroundStyle(interfaceColor)
            .frame(width: 52, height: 52)
            .background(interfaceColor.opacity(0.12), in: Circle())
    }

    private var interfaceColor: Color {
        switch snapshot.interface {
        case .wifi: return .blue
        case .cellular: return .green
        case .wiredEthernet: return .orange
        case .loopback: return .purple
        case .other: return .gray
        case .unavailable: return .red
        }
    }

    private var statusPulse: some View {
        Circle()
            .fill(snapshot.isConnected ? Color.green : Color.red)
            .frame(width: 14, height: 14)
            .overlay {
                if snapshot.isConnected {
                    Circle()
                        .stroke(Color.green.opacity(0.4), lineWidth: 2)
                        .scaleEffect(1.6)
                        .animation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true), value: snapshot.isConnected)
                }
            }
    }
}

private struct PropertyBadge: View {
    let label: String
    let value: Bool
    let systemImage: String

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: systemImage)
                .font(.caption)
                .foregroundStyle(value ? .primary : .tertiary)
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Text(value ? "Yes" : "No")
                    .font(.caption.bold())
                    .foregroundStyle(value ? .primary : .tertiary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(8)
        .background(value ? Color.accentColor.opacity(0.08) : Color.gray.opacity(0.06), in: RoundedRectangle(cornerRadius: 8))
    }
}
