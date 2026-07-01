import Foundation

struct TicketExtractionResult: Equatable {
    var ocrText: String
    var ocrConfidence: Float?
    var barcodePayload: String?
    var barcodeFormat: BarcodeFormat?
    var warnings: [String]

    var hasOCRText: Bool {
        !ocrText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var hasBarcode: Bool {
        !(barcodePayload ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func suggestedDraft() -> TicketDraft {
        let lines = ocrText
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        let firstLine = lines.first ?? ""
        let secondLine = lines.dropFirst().first ?? ""
        let detectedDate = Self.firstDetectedDate(in: ocrText)
        let inferredType = Self.inferTicketType(from: ocrText)

        return TicketDraft(
            title: firstLine.isEmpty ? "Untitled Ticket" : firstLine,
            venueName: secondLine.isEmpty ? firstLine : secondLine,
            locationName: "",
            visitDate: detectedDate ?? .now,
            endDate: nil,
            ticketType: inferredType,
            theme: .ocean
        )
    }

    private static func firstDetectedDate(in text: String) -> Date? {
        guard let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.date.rawValue) else {
            return nil
        }

        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        return detector.firstMatch(in: text, options: [], range: range)?.date
    }

    private static func inferTicketType(from text: String) -> String {
        let lowercaseText = text.lowercased()
        if lowercaseText.contains("museum") { return "Museum" }
        if lowercaseText.contains("boarding") || lowercaseText.contains("gate") { return "Travel" }
        if lowercaseText.contains("admission") || lowercaseText.contains("entry") { return "Admission" }
        if lowercaseText.contains("tour") { return "Tour" }
        return ""
    }
}

struct TicketDraft: Equatable {
    var title: String = "Untitled Ticket"
    var venueName: String = ""
    var locationName: String = ""
    var visitDate: Date = .now
    var endDate: Date?
    var ticketType: String = ""
    var theme: PassTheme = .ocean

    var normalizedTitle: String {
        let trimmed = title.trimmedForStorage
        return trimmed.isEmpty ? "Untitled Ticket" : trimmed
    }

    var normalizedVenueName: String {
        venueName.trimmedForStorage
    }

    var normalizedLocationName: String {
        locationName.trimmedForStorage
    }

    var normalizedTicketType: String? {
        ticketType.trimmedNilIfEmpty
    }
}

extension String {
    var trimmedForStorage: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var trimmedNilIfEmpty: String? {
        let trimmed = trimmedForStorage
        return trimmed.isEmpty ? nil : trimmed
    }
}
