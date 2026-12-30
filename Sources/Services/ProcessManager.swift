import Foundation

final class ProcessManager {

    // Common locations for the dnscrypt-proxy executable
    private let candidates: [InstallationCandidate] = [
        // Homebrew - Apple Silicon
        .init("/opt/homebrew/sbin/dnscrypt-proxy", source: .homebrew),
        .init("/opt/homebrew/opt/dnscrypt-proxy/sbin/dnscrypt-proxy", source: .homebrew),

        // Homebrew - Intel
        .init("/usr/local/sbin/dnscrypt-proxy", source: .homebrew),
        .init("/usr/local/opt/dnscrypt-proxy/sbin/dnscrypt-proxy", source: .homebrew),

        // MacPorts
        .init("/opt/local/sbin/dnscrypt-proxy", source: .macPorts),
        .init("/opt/local/bin/dnscrypt-proxy", source: .macPorts),

        // Additional locations
        .init("/opt/homebrew/bin/dnscrypt-proxy", source: .homebrew),
        .init("/usr/local/bin/dnscrypt-proxy", source: .unknown),
    ]

    // Searches for existing installations
    func detectInstallations() -> [DNSCryptInstallation] {
        let fileManager = FileManager.default
        var installations: [DNSCryptInstallation] = []
        var seenURLs: Set<URL> = []

        for candidate in candidates {
            let resolvedURL = candidate.executableURL.resolvingSymlinksInPath()
            let path = resolvedURL.path

            guard
                let values = try? resolvedURL.resourceValues(
                    forKeys: [.isRegularFileKey]
                )
            else {
                continue
            }

            guard values.isRegularFile == true else {
                continue
            }

            guard fileManager.isExecutableFile(atPath: path) else {
                continue
            }

            guard seenURLs.insert(resolvedURL).inserted else {
                continue
            }

            installations.append(
                .init(
                    executableURL: candidate.executableURL,
                    source: candidate.expectedSource
                )
            )
        }

        return installations
    }
}

extension ProcessManager {
    func execute(
        executable: URL,
        arguments: [String]
    ) async throws -> ProcessResult {

        try await Task.detached(priority: .utility) {

            let process = Process()
            let pipe = Pipe()

            process.executableURL = executable
            process.arguments = arguments

            process.standardOutput = pipe
            process.standardError = pipe

            try process.run()

            pipe.fileHandleForWriting.closeFile()

            let data = pipe.fileHandleForReading.readDataToEndOfFile()

            process.waitUntilExit()

            return ProcessResult(
                output: String(decoding: data, as: UTF8.self),
                exitCode: process.terminationStatus)
        }.value
    }
}
