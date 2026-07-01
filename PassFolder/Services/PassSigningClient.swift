import Foundation

enum PassSigningClientError: LocalizedError {
    case serverURLMissing
    case notImplemented

    var errorDescription: String? {
        switch self {
        case .serverURLMissing:
            "Add a pass signing server URL in Settings before exporting to Wallet."
        case .notImplemented:
            "Pass signing is intentionally disabled in the iOS app for Milestone 1."
        }
    }
}

struct PassSigningClient {
    var serverURL: URL?

    func requestSignedPass(for ticket: PassTicket) async throws -> Data {
        guard serverURL != nil else {
            throw PassSigningClientError.serverURLMissing
        }

        _ = ticket
        throw PassSigningClientError.notImplemented
    }
}
