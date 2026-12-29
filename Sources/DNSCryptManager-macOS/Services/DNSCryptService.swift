import Foundation

final class DNSCryptService {
    private let processManager = ProcessManager()

    func getVersion(
        installation: DNSCryptInstallation
    ) async throws -> ProcessResult {

        try await processManager.execute(
            executable: installation.executableURL,
            arguments: ["-version"]
        )
    }
}
