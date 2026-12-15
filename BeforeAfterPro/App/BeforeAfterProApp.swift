import OSLog
import SwiftData
import SwiftUI

@main
struct BeforeAfterProApp: App {
    private let container: ModelContainer?

    init() {
        do {
            container = try ModelStore.makeContainer()
        } catch {
            container = nil
            Logger(subsystem: "BeforeAfterPro", category: "Storage")
                .error("Could not open the local store: \(error.localizedDescription, privacy: .private)")
        }
    }

    var body: some Scene {
        WindowGroup {
            if let container {
                RootTabView()
                    .modelContainer(container)
            } else {
                AppEmptyState(
                    title: "Storage unavailable",
                    message: "Close and reopen the app to try again.",
                    symbol: "externaldrive.badge.exclamationmark"
                )
                .padding(AppSpacing.screen)
            }
        }
    }
}
