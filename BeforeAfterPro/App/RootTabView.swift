import SwiftData
import SwiftUI

struct RootTabView: View {
    @State private var showsJobCreationNotice = false

    var body: some View {
        TabView {
            NavigationStack {
                HomeView(onCreateJob: showJobCreationNotice)
            }
            .tabItem { Label("Home", systemImage: "house") }

            NavigationStack {
                JobsView(onAddJob: showJobCreationNotice)
            }
            .tabItem { Label("Jobs", systemImage: "folder") }

            NavigationStack {
                TemplatesView()
            }
            .tabItem { Label("Templates", systemImage: "square.grid.2x2") }

            NavigationStack {
                SettingsView()
            }
            .tabItem { Label("Settings", systemImage: "gearshape") }
        }
        .tint(AppColor.accent)
        .alert("Job creation is coming", isPresented: $showsJobCreationNotice) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("You’ll be able to add jobs in a future update.")
        }
    }

    private func showJobCreationNotice() {
        showsJobCreationNotice = true
    }
}

#Preview {
    if let container = try? ModelStore.makeContainer(inMemory: true) {
        RootTabView()
            .modelContainer(container)
    } else {
        Text("Preview storage unavailable")
    }
}
