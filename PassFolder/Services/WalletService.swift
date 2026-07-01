import Foundation
import PassKit

enum WalletServiceError: LocalizedError {
    case cannotCreatePassController

    var errorDescription: String? {
        switch self {
        case .cannotCreatePassController:
            "Apple Wallet could not present this pass."
        }
    }
}

struct WalletService {
    var canPresentWalletPasses: Bool {
        PKAddPassesViewController.canAddPasses()
    }

    func makeAddPassesViewController(passData: Data) throws -> PKAddPassesViewController {
        let pass = try PKPass(data: passData)
        guard let controller = PKAddPassesViewController(pass: pass) else {
            throw WalletServiceError.cannotCreatePassController
        }
        return controller
    }
}
