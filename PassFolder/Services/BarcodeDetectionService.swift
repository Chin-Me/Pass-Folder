import Foundation
import UIKit
import Vision

struct BarcodeDetectionResult: Equatable {
    var payload: String
    var format: BarcodeFormat
}

enum BarcodeDetectionServiceError: LocalizedError {
    case imageCannotBeRead

    var errorDescription: String? {
        switch self {
        case .imageCannotBeRead:
            "The selected image could not be read for barcode detection."
        }
    }
}

struct BarcodeDetectionService {
    func detectBarcode(in image: UIImage) async throws -> BarcodeDetectionResult? {
        guard let cgImage = image.cgImage else {
            throw BarcodeDetectionServiceError.imageCannotBeRead
        }

        return try await Task.detached(priority: .userInitiated) {
            let request = VNDetectBarcodesRequest()
            let handler = VNImageRequestHandler(
                cgImage: cgImage,
                orientation: CGImagePropertyOrientation(image.imageOrientation),
                options: [:]
            )
            try handler.perform([request])

            guard let bestObservation = (request.results ?? [])
                .filter({ ($0.payloadStringValue ?? "").isEmpty == false })
                .max(by: { $0.confidence < $1.confidence }),
                let payload = bestObservation.payloadStringValue
            else {
                return nil
            }

            return BarcodeDetectionResult(
                payload: payload,
                format: BarcodeFormat(symbology: bestObservation.symbology)
            )
        }.value
    }
}
