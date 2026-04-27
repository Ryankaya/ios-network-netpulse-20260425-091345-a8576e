# NetPulse

A production-level SwiftUI iOS app demonstrating the **Network framework** (`NWPathMonitor`, `NWConnection`, `NWBrowser`, `NWListener`) built with MVVM architecture.

## Feature: Network Framework

The Network framework provides modern, Swift-native APIs for monitoring network connectivity, making TCP/UDP connections, and discovering Bonjour services — all without the overhead of URLSession or legacy CFNetwork APIs.

### What This App Demonstrates

| Tab | API | Purpose |
|-----|-----|---------|
| **Status** | `NWPathMonitor` | Real-time network path monitoring (Wi-Fi, Cellular, Ethernet, VPN detection) |
| **Ping** | `NWConnection` | TCP handshake latency measurement to custom hosts |
| **Discovery** | `NWBrowser` + `NWListener` | Bonjour/mDNS service discovery and advertisement |

### Key Implementation Details

- **`NWPathMonitor`** delivers path updates on a background queue; results are dispatched to `@MainActor` via `Task { @MainActor in }` — no manual `DispatchQueue.main.async` needed
- **`NWConnection`** TCP connects measure real-world RTT from `connection.start()` to `.ready` state — much closer to true latency than ICMP ping
- **`NWBrowser`** uses `NWBrowser.Descriptor.bonjourWithTXTRecord` to discover service types (`_http._tcp`, `_ssh._tcp`, `_smb._tcp`, etc.) with zero socket management
- **`NWListener`** advertises a `_netpulse._tcp` Bonjour service so other devices on the LAN can discover this app
- All path/connection state is modelled as value types (`NetworkPathSnapshot`, `PingResult`) and published via `@Published` ViewModels with `@MainActor` isolation

## Architecture

```
MVVM
├── Models (structs, enums — Codable)
│   ├── NetworkPathSnapshot   — NWPath → value type
│   ├── HostTarget            — ping target definition
│   ├── PingResult            — single TCP connect result
│   ├── HostPingSession       — per-host session + history
│   └── BonjourService        — discovered mDNS service
├── ViewModels (@MainActor ObservableObject)
│   ├── NetworkPathViewModel  — owns NWPathMonitor lifetime
│   ├── PingViewModel         — owns NWConnection pool
│   └── DiscoveryViewModel    — owns NWBrowser array + NWListener
└── Views (SwiftUI, no business logic)
    ├── DashboardView          — live path card + history
    ├── PingView               — TCP latency tester + Swift Charts
    └── DiscoveryView          — Bonjour service list + advertise toggle
```

## Requirements

- iOS 16.2+
- Xcode 15+
- Local network permission (prompted on first Bonjour scan)

## Apple Documentation

- [Network framework overview](https://developer.apple.com/documentation/network)
- [NWPathMonitor — monitoring network path changes](https://developer.apple.com/documentation/network/nwpathmonitor)
- [NWConnection — creating a network connection](https://developer.apple.com/documentation/network/nwconnection)
- [NWBrowser — browsing for nearby network services](https://developer.apple.com/documentation/network/nwbrowser)
- [NWListener — listening for incoming network connections](https://developer.apple.com/documentation/network/nwlistener)
