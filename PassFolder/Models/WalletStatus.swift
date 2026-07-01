import Foundation

enum WalletStatus: String, CaseIterable, Codable, Identifiable {
    case requiresSigningServer
    case readyToExport
    case addedToWallet
    case failed

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .requiresSigningServer: "Signing Server Required"
        case .readyToExport: "Ready to Export"
        case .addedToWallet: "Added to Wallet"
        case .failed: "Export Failed"
        }
    }
}
