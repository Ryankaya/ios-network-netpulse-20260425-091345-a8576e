import SwiftUI
import Charts

struct PingResultRow: View {
    let session: HostPingSession
    let onPing: () -> Void
    let onClear: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                statusIndicator
                VStack(alignment: .leading, spacing: 2) {
                    Text(session.target.label)
                        .font(.subheadline.bold())
                    Text("\(session.target.host):\(session.target.port)")
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                }
                Spacer()
                statsStack
                Button(action: onPing) {
                    Image(systemName: session.isRunning ? "arrow.triangle.2.circlepath" : "arrow.clockwise")
                        .symbolEffect(.rotate, isActive: session.isRunning)
                        .foregroundStyle(.accentColor)
                }
                .disabled(session.isRunning)
            }
            .padding()

            if !session.results.isEmpty {
                latencyChart
                    .padding(.horizontal)
                    .padding(.bottom, 12)
            }
        }
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
        .contextMenu {
            Button(role: .destructive, action: onClear) {
                Label("Clear Results", systemImage: "trash")
            }
        }
    }

    private var statusIndicator: some View {
        let status = session.lastResult?.status ?? .running
        return Image(systemName: status.systemImage)
            .foregroundStyle(indicatorColor(status))
            .font(.title3)
            .frame(width: 32)
    }

    private func indicatorColor(_ status: PingStatus) -> Color {
        switch status {
        case .success:
            let ms = session.lastResult?.latencyMs ?? 999
            if ms < 50 { return .green }
            if ms < 150 { return .yellow }
            return .orange
        case .timeout: return .orange
        case .failed: return .red
        case .running: return .accentColor
        }
    }

    private var statsStack: some View {
        VStack(alignment: .trailing, spacing: 2) {
            if let avg = session.averageLatency {
                Text(String(format: "%.1f ms", avg))
                    .font(.subheadline.bold().monospaced())
            }
            Text(String(format: "%.0f%%", session.successRate))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var latencyChart: some View {
        let data = session.results.suffix(20).enumerated().map { (i, r) in
            (index: i, value: r.latencyMs ?? 0, status: r.status)
        }

        return Chart(data, id: \.index) { item in
            if item.status == .success {
                BarMark(
                    x: .value("Sample", item.index),
                    y: .value("Latency (ms)", item.value)
                )
                .foregroundStyle(barColor(ms: item.value))
                .cornerRadius(3)
            }
        }
        .frame(height: 60)
        .chartYAxis(.hidden)
        .chartXAxis(.hidden)
    }

    private func barColor(ms: Double) -> Color {
        if ms < 50 { return .green }
        if ms < 150 { return .yellow }
        return .orange
    }
}
