import Combine
import Foundation

@MainActor
final class DashboardViewModel: ObservableObject {

    @Published private(set) var installations: [DNSCryptInstallation] = []
    @Published private(set) var selectedInstallation: DNSCryptInstallation?
    @Published private(set) var version: String?
    @Published private(set) var errorMessage: String?
    @Published private(set) var isLoading = false

    private let processManager = ProcessManager()
    private let dnsCryptService = DNSCryptService()

    var isInstalled: Bool {
        !installations.isEmpty
    }

    func checkInstallation() {
        let previousURL = selectedInstallation?.executableURL

        installations = processManager.detectInstallations()

        let matchingInstallation = installations.first { installation in
            installation.executableURL == previousURL
        }
        selectedInstallation = matchingInstallation ?? installations.first

        version = nil
        errorMessage = nil
    }

    func checkVersion() async {

        guard !isLoading else {
            return
        }

        guard let installation = selectedInstallation else {
            errorMessage = "No DNSCrypt installation is selected."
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
