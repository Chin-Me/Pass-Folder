import SwiftUI

struct PassPreviewCard: View {
    let ticket: PassTicket

    private var image: UIImage? {
        ImageStorageService.shared.loadImage(filename: ticket.artworkImageFilename ?? ticket.originalImageFilename)
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(ticket.theme.gradient)
                .shadow(color: .black.opacity(0.16), radius: 16, x: 0, y: 8)

            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .opacity(0.18)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }

            VStack(alignment: .leading, spacing: 20) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        Label(ticket.ticketType ?? "Ticket", systemImage: "ticket.fill")
                            .font(.subheadline.weight(.semibold))
                        Text("Personal organizer copy")
                            .font(.caption)
                            .opacity(0.78)
                    }

                    Spacer()

                    Image(systemName: ticket.barcodePayload == nil ? "barcode" : "barcode.viewfinder")
                        .font(.title2.weight(.semibold))
                }

                Spacer(minLength: 20)

                VStack(alignment: .leading, spacing: 8) {
                    Text(ticket.title)
                        .font(.title2.weight(.bold))
                        .lineLimit(2)

                    Text(ticket.venueName.isEmpty ? "Venue not set" : ticket.venueName)
                        .font(.headline)
                        .lineLimit(1)

                    if ticket.locationName.isEmpty == false {
                        Label(ticket.locationName, systemImage: "mappin.and.ellipse")
                            .font(.subheadline)
                            .lineLimit(1)
                    }
                }

                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Visit")
                            .font(.caption.weight(.semibold))
                            .opacity(0.75)
                        Text(ticket.visitDate.formatted(date: .abbreviated, time: .shortened))
                            .font(.subheadline.weight(.semibold))
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Barcode")
                            .font(.caption.weight(.semibold))
                            .opacity(0.75)
                        Text(ticket.barcodeFormat?.displayName ?? "None")
                            .font(.subheadline.weight(.semibold))
                    }
                }
            }
            .foregroundStyle(ticket.theme.foregroundColor)
            .padding(22)
        }
        .aspectRatio(1.58, contentMode: .fit)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(ticket.title), \(ticket.venueName), \(ticket.visitDate.formatted(date: .abbreviated, time: .shortened))")
    }
}
