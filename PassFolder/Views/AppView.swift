import SwiftUI

enum AppTab: String, CaseIterable, Identifiable {
    case tickets
    case settings

    var id: String { rawValue }

    @ViewBuilder
    var label: some View {
        switch self {
        case .tickets:
            Label("Tickets", systemImage: "ticket")
        case .settings:
            Label("Settings", systemImage: "gearshape")
        }
    }
}

struct AppView: View {
    @State private var selectedTab: AppTab = .tickets

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                TicketListView()
            }
            .tabItem { AppTab.tickets.label }
            .tag(AppTab.tickets)

            NavigationStack {
                SettingsView()
            }
            .tabItem { AppTab.settings.label }
            .tag(AppTab.settings)
        }
    }
}
