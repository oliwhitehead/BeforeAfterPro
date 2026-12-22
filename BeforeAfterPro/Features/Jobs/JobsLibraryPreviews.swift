#if DEBUG
import SwiftData
import SwiftUI

#Preview("Empty · Light") {
    JobsLibraryPreview(populated: false)
        .preferredColorScheme(.light)
}

#Preview("Empty · Dark") {
    JobsLibraryPreview(populated: false)
        .preferredColorScheme(.dark)
}

#Preview("Saved jobs · Light") {
    JobsLibraryPreview(populated: true)
        .preferredColorScheme(.light)
}

#Preview("Saved jobs · Dark") {
    JobsLibraryPreview(populated: true)
        .preferredColorScheme(.dark)
}

#Preview("Saved jobs · Accessibility") {
    JobsLibraryPreview(populated: true)
        .dynamicTypeSize(.accessibility3)
        .preferredColorScheme(.light)
}

#Preview("Saved jobs · Small iPhone", traits: .fixedLayout(width: 375, height: 667)) {
    JobsLibraryPreview(populated: true)
        .preferredColorScheme(.light)
}

#Preview("No matching jobs") {
    JobsLibraryPreview(populated: true, searchText: "Tractor")
        .preferredColorScheme(.light)
}

#Preview("Saved jobs · App tabs") {
    JobsLibraryPreview(populated: true, showsAppTabs: true)
        .preferredColorScheme(.light)
}

private struct JobsLibraryPreview: View {
    let populated: Bool
    var searchText = ""
    var showsAppTabs = false

    var body: some View {
        if let container = try? Self.makeContainer(populated: populated) {
            Group {
                if showsAppTabs {
                    RootTabView(initialTab: .jobs)
                } else {
                    NavigationStack {
                        JobsView(initialFilters: JobLibraryFilters(searchText: searchText), onAddJob: {})
                    }
                    .tint(AppColor.accent)
                }
            }
            .modelContainer(container)
        } else {
            Text("Preview storage unavailable")
        }
    }

    private static func makeContainer(populated: Bool) throws -> ModelContainer {
        let container = try ModelStore.makeContainer(inMemory: true)
        guard populated else { return container }

        let samples: [(String, String?, JobStatus)] = [
            ("Volkswagen Golf", "Full detail", .completed),
            ("Mercedes C-Class", "Maintenance wash", .completed),
            ("Range Rover Sport", "Exterior enhancement", .completed),
            ("Audi A4", "Interior deep clean", .completed),
            ("BMW 3 Series", "Full detail", .inProgress),
            ("Ford Focus • Interior restoration after a long winter of family road trips", nil, .inProgress)
        ]

        for (index, sample) in samples.enumerated() {
            let date = Date.now.addingTimeInterval(-Double(samples.count - index) * 86_400)
            let job = Job(title: sample.0, createdAt: date, status: sample.2)
            job.jobDate = date
            job.referenceNumber = JobReferenceService.format(index + 1)
            job.serviceType = sample.1
            container.mainContext.insert(job)
        }
        try container.mainContext.save()
        return container
    }
}
#endif
