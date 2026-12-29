import Foundation

struct ProcessResult: Sendable {
    let output: String
    let exitCode: Int32

    var succeeded: Bool {
        exitCode == 0
    }
}
