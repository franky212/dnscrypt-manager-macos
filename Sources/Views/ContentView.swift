import SwiftUI

struct ContentView: View {

    @StateObject private var viewModel = DashboardViewModel()

    var body: some View {
        VStack(spacing: 20) {
            Text("DNSCrypt Manager").font(.largeTitle).bold()

            if let installation = viewModel.selectedInstallation {
                Label(
                    "Installation Found",
                    systemImage: "checkmark.circle.fill"
                )
                .foregroundStyle(.green)
            } else {
                Label(
                    "Installation Not Found",
                    systemImage: "xmark.circle.fill"
                )
                .foregroundStyle(.red)
            }

            Button("Detect Installation") {
                viewModel.checkInstallation()
            }

            Button("Check Version") {
                Task {
                    await viewModel.checkVersion()
                }
            }
            .disabled(viewModel.selectedInstallation == nil || viewModel.isLoading)

            if viewModel.isLoading {
                ProgressView()
            }

            if let version = viewModel.version {
                Text("Version: \(version)")
                    .font(.headline)
            }

            if let error = viewModel.errorMessage {
                Text(error)
                    .font(.headline)
            }
        }
        .padding(30)
        .frame(minWidth: 500, minHeight: 350)
        .onAppear {
            viewModel.checkInstallation()
        }
    }
}
