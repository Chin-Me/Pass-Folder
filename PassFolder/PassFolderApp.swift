import SwiftData
import SwiftUI

@main
struct PassFolderApp: App {
    var body: some Scene {
        WindowGroup {
            AppView()
        }
        .modelContainer(for: PassTicket.self)
    }
}
