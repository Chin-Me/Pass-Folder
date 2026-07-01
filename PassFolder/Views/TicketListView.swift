import SwiftData
import SwiftUI

private enum TicketListSheet: Identifiable {
    case addTicket

    var id: String { "add-ticket" }
}

struct TicketListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \PassTicket.createdAt, order: .reverse) private var tickets: [PassTicket]
    @State private var presentedSheet: TicketListSheet?

    private let columns = [
        GridItem(.adaptive(minimum: 170), spacing: 16)
    ]

    var body: some View {
        Group {
            if tickets.isEmpty {
                ContentUnavailableView {
                    Label("No Tickets Yet", systemImage: "ticket")
                } description: {
                    Text("Import a ticket image to extract text and barcodes, then confirm the details before saving.")
                } actions: {
                    Button {
                        presentedSheet = .addTicket
                    } label: {
                        Label("Add Ticket", systemImage: "plus")
                    }
                    .buttonStyle(.borderedProminent)
                }
            } else {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(tickets) { ticket in
                            NavigationLink {
                                TicketDetailView(ticket: ticket)
                            } label: {
                                TicketGridCard(ticket: ticket)
                            }
                            .buttonStyle(.plain)
                            .contextMenu {
                                Button(role: .destructive) {
                                    delete(ticket)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                    .padding()
                }
                .background(Color(.systemGroupedBackground))
            }
        }
        .navigationTitle("Pass Folder")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    presentedSheet = .addTicket
                } label: {
                    Label("Add Ticket", systemImage: "plus")
                }
            }
        }
        .sheet(item: $presentedSheet) { sheet in
            switch sheet {
            case .addTicket:
                AddTicketFlowView()
            }
        }
    }

    private func delete(_ ticket: PassTicket) {
        modelContext.delete(ticket)
        try? modelContext.save()
    }
}

private struct TicketGridCard: View {
    let ticket: PassTicket

    private var image: UIImage? {
        ImageStorageService.shared.loadImage(filename: ticket.artworkImageFilename ?? ticket.originalImageFilename)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(ticket.theme.gradient)
                    .aspectRatio(1.35, contentMode: .fit)

                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .opacity(0.26)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }

                VStack(alignment: .leading, spacing: 6) {
                    Label(ticket.ticketType ?? "Ticket", systemImage: "ticket.fill")
                        .font(.caption.weight(.semibold))
                    Text(ticket.title)
                        .font(.headline.weight(.semibold))
                        .lineLimit(2)
                    Text(ticket.visitDate, style: .date)
                        .font(.caption)
                }
                .foregroundStyle(ticket.theme.foregroundColor)
                .padding(14)
            }

            Text(ticket.venueName.isEmpty ? "Venue not set" : ticket.venueName)
                .font(.subheadline)
                .foregroundStyle(.primary)
                .lineLimit(1)
        }
        .padding(10)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(ticket.title), \(ticket.venueName)")
    }
}
