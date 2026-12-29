import Combine
import Foundation

@MainActor
final class DashboardViewModel: ObservableObject {

    @Published private(set) var installation: DNSCryptInstallation?
    @Published private(set) var version: String?
    @Published private(set) var errorMessage: String?
    @Published private(set) var isLoading = false

    private let processManager = ProcessManager()
    private let dnsCryptService = DNSCryptService()

    var isInstalled: Bool {
        installation != nil
    }

    func checkInstallation() {
        installation = processManager.detectInstallation()
        version = nil
        errorMessage = nil
    }

    func checkVersion() async {

        guard !isLoading else {
            return
        }

        guard let installation = installation else {
            errorMessage = "dnscrypt-proxy is not installed."
            return
        }

        isLoading = true
        errorMessage = nil
        version = nil

        defer {
            isLoading = false
        }

        do {
            let result = try await dnsCryptService.getVersion(
                installation: installation
            )

            if result.succeeded {
                version = result.output.trimmingCharacters(
                    in: .whitespacesAndNewlines
                )
            } else {
                errorMessage = result.output
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
