import Foundation
import UIKit
import Vision

struct OCRResult: Equatable {
    var text: String
    var averageConfidence: Float?
}

enum OCRServiceError: LocalizedError {
    case imageCannotBeRead

    var errorDescription: String? {
        switch self {
        case .imageCannotBeRead:
            "The selected image could not be read."
        }
    }
}

struct OCRService {
    func recognizeText(in image: UIImage) async throws -> OCRResult {
        guard let cgImage = image.cgImage else {
            throw OCRServiceError.imageCannotBeRead
        }

        return try await Task.detached(priority: .userInitiated) {
            let request = VNRecognizeTextRequest()
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true
            request.automaticallyDetectsLanguage = true

            let handler = VNImageRequestHandler(
                cgImage: cgImage,
                orientation: CGImagePropertyOrientation(image.imageOrientation),
                options: [:]
            )
            try handler.perform([request])

            let recognizedLines = (request.results ?? []).compactMap { observation -> (String, Float)? in
                guard let candidate = observation.topCandidates(1).first else {
                    return nil
                }
                return (candidate.string, candidate.confidence)
            }

            let text = recognizedLines.map(\.0).joined(separator: "\n")
            let confidence = recognizedLines.isEmpty
                ? nil
                : recognizedLines.map(\.1).reduce(0, +) / Float(recognizedLines.count)

            return OCRResult(text: text, averageConfidence: confidence)
        }.value
    }
}
