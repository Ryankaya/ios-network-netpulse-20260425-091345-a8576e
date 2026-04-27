import SwiftUI

struct ServiceRow: View {
    let service: BonjourService

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: service.systemImage)
                .font(.title2)
                .foregroundStyle(.accentColor)
                .frame(width: 40, height: 40)
                .background(Color.accentColor.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 3) {
                Text(service.displayName)
                    .font(.subheadline.bold())
                Text(service.type)
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)
                if let host = service.resolvedHost, let port = service.resolvedPort {
                    Text("\(host):\(port)")
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text(service.serviceTypeLabel)
                    .font(.caption2.bold())
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(Color.accentColor.opacity(0.15), in: Capsule())
                    .foregroundStyle(.accentColor)
                Text(service.discoveredAt, style: .time)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 4)
    }
}
