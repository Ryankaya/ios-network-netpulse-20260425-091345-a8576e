import Foundation
import Network
import Combine

@MainActor
final class DiscoveryViewModel: ObservableObject {
    @Published var discoveredServices: [BonjourService] = []
    @Published var isScanning: Bool = false
    @Published var selectedTypes: Set<BonjourServiceType> = Set(BonjourServiceType.allCases)
    @Published var isAdvertising: Bool = false

    private var browsers: [NWBrowser] = []
    private var listener: NWListener?
    private let queue = DispatchQueue(label: "com.ryankaya.netpulse.discovery")

    func startScanning() {
        guard !isScanning else { return }
        isScanning = true
        discoveredServices.removeAll()

        for serviceType in selectedTypes {
            let descriptor = NWBrowser.Descriptor.bonjourWithTXTRecord(type: serviceType.rawValue, domain: "local.")
            let params = NWParameters()
            params.includePeerToPeer = true
            let browser = NWBrowser(for: descriptor, using: params)

            browser.browseResultsChangedHandler = { [weak self] results, changes in
                Task { @MainActor in
                    self?.handleBrowseChanges(changes, serviceType: serviceType)
                }
            }
            browser.start(queue: queue)
            browsers.append(browser)
        }
    }

    func stopScanning() {
        browsers.forEach { $0.cancel() }
        browsers.removeAll()
        isScanning = false
    }

    func toggleAdvertising() {
        if isAdvertising {
            listener?.cancel()
            listener = nil
            isAdvertising = false
        } else {
            startAdvertising()
        }
    }

    private func startAdvertising() {
        guard let port = NWEndpoint.Port(rawValue: 54321) else { return }
        let params = NWParameters.tcp
        params.includePeerToPeer = true

        do {
            let l = try NWListener(using: params, on: port)
            l.service = NWListener.Service(name: "NetPulse", type: "_netpulse._tcp")
            l.stateUpdateHandler = { [weak self] state in
                Task { @MainActor in
                    self?.isAdvertising = (state == .ready)
                }
            }
            l.newConnectionHandler = { connection in connection.cancel() }
            l.start(queue: queue)
            listener = l
            isAdvertising = true
        } catch {
            isAdvertising = false
        }
    }

    private func handleBrowseChanges(_ changes: Set<NWBrowser.Result.Change>, serviceType: BonjourServiceType) {
        for change in changes {
            switch change {
            case .added(let result):
                if case .service(let name, let type, let domain, _) = result.endpoint {
                    let service = BonjourService(
                        id: UUID(),
                        name: name,
                        type: type,
                        domain: domain,
                        endpoint: result.endpoint,
                        discoveredAt: Date()
                    )
                    if !discoveredServices.contains(where: { $0.name == name && $0.type == type }) {
                        discoveredServices.append(service)
                        discoveredServices.sort { $0.discoveredAt > $1.discoveredAt }
                    }
                }
            case .removed(let result):
                if case .service(let name, let type, _, _) = result.endpoint {
                    discoveredServices.removeAll { $0.name == name && $0.type == type }
                }
            default:
                break
            }
        }
    }

    func clearDiscovered() {
        discoveredServices.removeAll()
    }
}
