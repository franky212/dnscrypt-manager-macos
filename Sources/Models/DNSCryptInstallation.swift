import Foundation

enum InstallationSource: String {
    case homebrew = "Homebrew"
    case macPorts = "MacPorts"
    case manual = "Manual"
    case managed = "DNSCrypt Manager"
    case unknown = "Unknown"
}

struct DNSCryptInstallation {
    let executableURL: URL
    let source: InstallationSource

    var path: String {
        executableURL.path
    }

    var isManaged: Bool {
        source == .managed
    }
}
