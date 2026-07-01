import SwiftUI

struct ExtractionReviewView: View {
    let image: UIImage
    let result: TicketExtractionResult
    @Binding var draft: TicketDraft
    var isSaving: Bool
    var saveAction: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                originalImagePreview

                if result.warnings.isEmpty == false {
                    warningsView
                }

                extractedTextSection
                barcodeSection
                TicketEditorView(draft: $draft)
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .safeAreaInset(edge: .bottom) {
            Button {
                saveAction()
            } label: {
                if isSaving {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                } else {
                    Text("Save Ticket")
                        .frame(maxWidth: .infinity)
                }
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(isSaving)
            .padding()
            .background(.regularMaterial)
        }
    }

    private var originalImagePreview: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Original Image")
                .font(.headline)

            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    private var warningsView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Review Needed", systemImage: "exclamationmark.triangle.fill")
                .font(.headline)
                .foregroundStyle(.orange)

            ForEach(result.warnings, id: \.self) { warning in
                Text(warning)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .background(Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var extractedTextSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("OCR Text")
                    .font(.headline)

                Spacer()

                if let confidence = result.ocrConfidence {
                    Text("\(Int(confidence * 100))% confidence")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Text(result.hasOCRText ? result.ocrText : "No OCR text found.")
                .font(.callout.monospaced())
                .foregroundStyle(result.hasOCRText ? .primary : .secondary)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    private var barcodeSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Detected Barcode")
                .font(.headline)

            VStack(alignment: .leading, spacing: 8) {
                Label(result.barcodeFormat?.displayName ?? "No barcode found", systemImage: result.hasBarcode ? "barcode.viewfinder" : "barcode")
                    .font(.subheadline.weight(.semibold))

                Text(result.barcodePayload ?? "No barcode payload was detected.")
                    .font(.callout.monospaced())
                    .foregroundStyle(result.hasBarcode ? .primary : .secondary)
                    .textSelection(.enabled)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }
}
