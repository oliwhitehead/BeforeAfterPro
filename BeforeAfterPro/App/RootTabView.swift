import SwiftData
import SwiftUI

struct RootTabView: View {
    enum Tab: Hashable {
        case home, jobs, templates, settings
    }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var selection: Tab
    @State private var showsNewJob = false
    @State private var pendingCreation: CreatedJob?
    @State private var createdJob: CreatedJob?

    init(initialTab: Tab = .home) {
        _selection = State(initialValue: initialTab)
    }

    var body: some View {
        TabView(selection: $selection) {
            NavigationStack {
                HomeView(onCreateJob: presentNewJob)
            }
            .tabItem { Label("Home", systemImage: "house") }
            .tag(Tab.home)

            NavigationStack {
                JobsView(createdJob: createdJob, onDismissCreatedJob: dismissCreatedJob, onAddJob: presentNewJob)
            }
            .tabItem { Label("Jobs", systemImage: "folder") }
            .tag(Tab.jobs)

            NavigationStack {
                TemplatesView()
            }
            .tabItem { Label("Templates", systemImage: "square.grid.2x2") }
            .tag(Tab.templates)

            NavigationStack {
                SettingsView()
            }
            .tabItem { Label("Settings", systemImage: "gearshape") }
            .tag(Tab.settings)
        }
        .tint(AppColor.accent)
        .sheet(isPresented: $showsNewJob, onDismiss: showCreatedJob) {
            NewJobView { pendingCreation = $0 }
        }
        .sensoryFeedback(.success, trigger: createdJob?.id) { _, next in next != nil }
        .task(id: createdJob?.id) {
            guard let id = createdJob?.id else { return }
            do {
                try await Task.sleep(for: .seconds(5))
                dismissCreatedJob(id)
            } catch {
                // A newer confirmation replaces this timer.
            }
        }
    }

    private func dismissCreatedJob(_ id: UUID) {
        guard createdJob?.id == id else { return }
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.25)) {
            createdJob = nil
        }
    }

    private func showCreatedJob() {
        guard let pendingCreation else { return }
        self.pendingCreation = nil
        selection = .jobs
        createdJob = pendingCreation
    }

    private func presentNewJob() {
        showsNewJob = true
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
