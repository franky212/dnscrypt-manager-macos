import Foundation

struct InstallationCandidate {
    let executableURL: URL
    let expectedSource: InstallationSource
}

extension InstallationCandidate {
    init(_ path: String, source: InstallationSource) {
        self.executableURL = URL(fileURLWithPath: path)
        self.expectedSource = source
    }
}
