import Foundation

final class ProcessManager {

    // Common locations for the dnscrypt-proxy executable
    private let possiblePaths = [
        "/Users/fdelaguila/Downloads/dnscrypt-proxy-macos_arm64-2.1.22/dnscrypt-proxy",
        "/opt/homebrew/bin/dnscrypt-proxy",
        "/usr/local/bin/dnscrypt-proxy",
        "/opt/local/bin/dnscrypt-proxy",
    ]

    // Searches for an existing installation
    func detectInstallation() -> DNSCryptInstallation? {
        let fileManager = FileManager.default

        for path in possiblePaths {
            if fileManager.isExecutableFile(atPath: path) {
                return DNSCryptInstallation(
                    executableURL: URL(fileURLWithPath: path),
                    source: .unknown
                )
            }
        }

        return nil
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
