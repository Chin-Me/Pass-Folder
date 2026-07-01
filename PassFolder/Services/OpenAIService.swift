import Foundation

enum OpenAIServiceError: LocalizedError {
    case notConfigured
    case notImplemented

    var errorDescription: String? {
        switch self {
        case .notConfigured:
            "Add an OpenAI API key in Settings before using AI extraction."
        case .notImplemented:
            "AI extraction is not part of Milestone 1."
        }
    }
}

struct OpenAIService {
    var keychainService = KeychainService()

    func hasStoredAPIKey() -> Bool {
        guard let apiKey = try? keychainService.read(account: KeychainService.openAIAPIKeyAccount) else {
            return false
        }
        return apiKey.trimmedForStorage.isEmpty == false
    }

    func refineExtraction(_ result: TicketExtractionResult) async throws -> TicketExtractionResult {
        guard hasStoredAPIKey() else {
            throw OpenAIServiceError.notConfigured
        }

        throw OpenAIServiceError.notImplemented
    }
}
