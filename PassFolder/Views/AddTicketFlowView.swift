import PhotosUI
import SwiftData
import SwiftUI

private enum AddTicketPhase: Equatable {
    case selecting
    case scanning
    case processing
    case review
}

struct AddTicketFlowView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var phase: AddTicketPhase = .selecting
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImage: UIImage?
    @State private var selectedImageData: Data?
    @State private var extractionResult: TicketExtractionResult?
    @State private var draft = TicketDraft()
    @State private var errorMessage: String?
    @State private var isSaving = false

    private let ocrService = OCRService()
    private let barcodeDetectionService = BarcodeDetectionService()
    private let imageStorageService = ImageStorageService.shared

    var body: some View {
        NavigationStack {
            content
                .navigationTitle(navigationTitle)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Close") {
                            dismiss()
                        }
                    }
                }
        }
        .onChange(of: selectedItem) { _, newItem in
            Task {
                await importPhotoItem(newItem)
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch phase {
        case .selecting:
            selectionView
        case .scanning:
            ScannerView { images in
                guard let image = images.first else {
                    phase = .selecting
                    return
                }
                Task {
                    await process(image: image, originalData: image.jpegData(compressionQuality: 0.94))
                }
            } onCancel: {
                phase = .selecting
            }
        case .processing:
            processingView
        case .review:
            if let selectedImage, let extractionResult {
                ExtractionReviewView(
                    image: selectedImage,
                    result: extractionResult,
                    draft: $draft,
                    isSaving: isSaving,
                    saveAction: saveTicket
                )
            } else {
                selectionView
            }
        }
    }

    private var navigationTitle: String {
        switch phase {
        case .selecting: "Add Ticket"
        case .scanning: "Scan Ticket"
        case .processing: "Reading Ticket"
        case .review: "Review Extraction"
        }
    }

    private var selectionView: some View {
        VStack(spacing: 24) {
            Image(systemName: "ticket")
                .font(.system(size: 52, weight: .semibold))
                .foregroundStyle(.tint)
                .padding(.top, 32)

            VStack(spacing: 8) {
                Text("Import a ticket image")
                    .font(.title2.weight(.semibold))

                Text("Pass Folder will run local OCR and barcode detection, then ask you to confirm the extracted details.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            VStack(spacing: 12) {
                PhotosPicker(selection: $selectedItem, matching: .images, photoLibrary: .shared()) {
                    Label("Choose from Photos", systemImage: "photo.on.rectangle")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)

                if ScanService.isDocumentCameraAvailable {
                    Button {
                        phase = .scanning
                    } label: {
                        Label("Scan with Camera", systemImage: "doc.viewfinder")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                } else {
                    Label("Camera scanning is unavailable here. Photo import is ready.", systemImage: "info.circle")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }

            if let errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color.red.opacity(0.08), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            }

            Spacer()
        }
        .padding()
    }

    private var processingView: some View {
        VStack(spacing: 18) {
            ProgressView()
                .controlSize(.large)
            Text("Reading the ticket image")
                .font(.headline)
            Text("OCR and barcode detection run locally on this device.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }

    private func importPhotoItem(_ item: PhotosPickerItem?) async {
        guard let item else { return }

        do {
            guard let data = try await item.loadTransferable(type: Data.self),
                  let image = UIImage(data: data)
            else {
                throw OCRServiceError.imageCannotBeRead
            }

            await process(image: image, originalData: data)
        } catch {
            phase = .selecting
            errorMessage = error.localizedDescription
        }
    }

    private func process(image: UIImage, originalData: Data?) async {
        phase = .processing
        errorMessage = nil
        selectedImage = image
        selectedImageData = originalData

        do {
            let ocrResult = try await ocrService.recognizeText(in: image)
            let barcodeResult = try await barcodeDetectionService.detectBarcode(in: image)
            let warnings = warningsForExtraction(ocrResult: ocrResult, barcodeResult: barcodeResult)
            let result = TicketExtractionResult(
                ocrText: ocrResult.text,
                ocrConfidence: ocrResult.averageConfidence,
                barcodePayload: barcodeResult?.payload,
                barcodeFormat: barcodeResult?.format,
                warnings: warnings
            )

            extractionResult = result
            draft = result.suggestedDraft()
            phase = .review
        } catch {
            phase = .selecting
            errorMessage = error.localizedDescription
        }
    }

    private func warningsForExtraction(
        ocrResult: OCRResult,
        barcodeResult: BarcodeDetectionResult?
    ) -> [String] {
        var warnings: [String] = []

        if ocrResult.text.trimmedForStorage.isEmpty {
            warnings.append("No OCR text was found. You can still enter ticket details manually.")
        } else if let confidence = ocrResult.averageConfidence, confidence < 0.55 {
            warnings.append("OCR confidence is low. Please review the extracted text carefully.")
        }

        if barcodeResult == nil {
            warnings.append("No barcode or QR code was detected.")
        }

        return warnings
    }

    private func saveTicket() {
        guard let selectedImage else { return }

        isSaving = true

        do {
            let imageFilename: String
            if let selectedImageData {
                imageFilename = try imageStorageService.saveOriginalImageData(selectedImageData)
            } else {
                imageFilename = try imageStorageService.saveOriginalImage(selectedImage)
            }

            let ticket = PassTicket(
                title: draft.normalizedTitle,
                venueName: draft.normalizedVenueName,
                locationName: draft.normalizedLocationName,
                visitDate: draft.visitDate,
                endDate: draft.endDate,
                ticketType: draft.normalizedTicketType,
                barcodePayload: extractionResult?.barcodePayload?.trimmedNilIfEmpty,
                barcodeFormat: extractionResult?.barcodeFormat,
                originalImageFilename: imageFilename,
                theme: draft.theme,
                walletStatus: .requiresSigningServer
            )

            modelContext.insert(ticket)
            try modelContext.save()
            dismiss()
        } catch {
            isSaving = false
            errorMessage = error.localizedDescription
        }
    }
}
