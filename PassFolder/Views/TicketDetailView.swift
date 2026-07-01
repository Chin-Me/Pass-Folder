import SwiftUI

struct TicketDetailView: View {
    let ticket: PassTicket

    private let walletService = WalletService()

    private var originalImage: UIImage? {
        ImageStorageService.shared.loadImage(filename: ticket.originalImageFilename)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                PassPreviewCard(ticket: ticket)
                    .padding(.top)

                detailSection
                walletSection
                originalScanSection
            }
            .padding(.horizontal)
            .padding(.bottom, 32)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(ticket.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var detailSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Ticket Details")
                .font(.headline)

            DetailRow(label: "Venue", value: ticket.venueName)
            DetailRow(label: "Location", value: ticket.locationName)
            DetailRow(label: "Visit Date", value: ticket.visitDate.formatted(date: .abbreviated, time: .shortened))

            if let endDate = ticket.endDate {
                DetailRow(label: "End Date", value: endDate.formatted(date: .abbreviated, time: .shortened))
            }

            DetailRow(label: "Type", value: ticket.ticketType ?? "")
            DetailRow(label: "Barcode", value: ticket.barcodePayload ?? "No barcode detected")
            DetailRow(label: "Barcode Format", value: ticket.barcodeFormat?.displayName ?? "None")
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var walletSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
            } label: {
                Label("Add to Apple Wallet", systemImage: "wallet.pass")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(true)

            Text(walletService.canPresentWalletPasses
                 ? "Wallet export requires a pass signing server."
                 : "Apple Wallet is unavailable on this device. Wallet export requires a pass signing server.")
                .font(.footnote)
                .foregroundStyle(.secondary)

            Text("Pass Folder preserves your original ticket image and organizes your own credentials. It does not create fake tickets or guarantee acceptance by a venue.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    @ViewBuilder
    private var originalScanSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Original Scan")
                .font(.headline)

            if let originalImage {
                Image(uiImage: originalImage)
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            } else {
                ContentUnavailableView("Image Missing", systemImage: "photo", description: Text("The saved ticket image could not be loaded."))
                    .frame(maxWidth: .infinity)
            }
        }
    }
}

private struct DetailRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Text(label)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
                .frame(width: 110, alignment: .leading)

            Text(value.isEmpty ? "Not set" : value)
                .font(.subheadline)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
