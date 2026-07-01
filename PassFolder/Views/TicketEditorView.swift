import SwiftUI

struct TicketEditorView: View {
    @Binding var draft: TicketDraft

    private var hasEndDate: Binding<Bool> {
        Binding {
            draft.endDate != nil
        } set: { hasDate in
            draft.endDate = hasDate ? draft.visitDate : nil
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Confirm Details")
                .font(.headline)

            Form {
                Section("Ticket") {
                    TextField("Title", text: $draft.title)
                    TextField("Venue name", text: $draft.venueName)
                    TextField("Location", text: $draft.locationName)
                    DatePicker("Visit date", selection: $draft.visitDate)
                    Toggle("Has end date", isOn: hasEndDate)
                    if draft.endDate != nil {
                        DatePicker(
                            "End date",
                            selection: Binding(
                                get: { draft.endDate ?? draft.visitDate },
                                set: { draft.endDate = $0 }
                            )
                        )
                    }
                    TextField("Ticket type", text: $draft.ticketType)
                }

                Section("Style") {
                    TemplatePickerView(selectedTheme: $draft.theme)
                }
            }
            .formStyle(.grouped)
            .frame(minHeight: 440)
            .scrollDisabled(true)
        }
    }
}
