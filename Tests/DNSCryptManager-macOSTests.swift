import Foundation
import Testing

@testable import DNSCryptManager_macOS

@Test func managedInstallationIsIdentifiedCorrectly() {
    // Arrange
    let installation = DNSCryptInstallation(
        executableURL: URL(
            filePath: "/example/dnscrypt-proxy"),
        source: .managed
    )

    // Act/Assert
    #expect(installation.isManaged)
}
