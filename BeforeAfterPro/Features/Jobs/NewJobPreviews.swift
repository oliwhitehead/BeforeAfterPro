#if DEBUG
import SwiftData
import SwiftUI

#Preview("Empty · Light") {
    NewJobPreview().preferredColorScheme(.light)
}

#Preview("Empty · Dark") {
    NewJobPreview().preferredColorScheme(.dark)
}

#Preview("Populated · Light") {
    NewJobPreview(draft: NewJobSamples.populated).preferredColorScheme(.light)
}

#Preview("Populated · Dark") {
    NewJobPreview(draft: NewJobSamples.populated).preferredColorScheme(.dark)
}

#Preview("Free-text service") {
    NewJobPreview(draft: NewJobSamples.custom)
}

#Preview("Validation errors") {
    NewJobPreview(draft: NewJobSamples.invalid)
}

#Preview("Accessibility text") {
    NewJobPreview(draft: NewJobSamples.custom).dynamicTypeSize(.accessibility3)
}

#Preview("Small iPhone", traits: .fixedLayout(width: 375, height: 667)) {
    NewJobPreview(draft: NewJobSamples.populated)
}

private struct NewJobPreview: View {
    var draft = JobDraft()

    var body: some View {
        if let container = try? ModelStore.makeContainer(inMemory: true) {
            NewJobView(initialDraft: draft) { _ in }
                .modelContainer(container)
        } else {
            Text("Preview storage unavailable")
        }
    }
}

private enum NewJobSamples {
    static var populated: JobDraft {
        JobDraft(
            title: "BMW 3 Series",
            customerName: "James Example",
            service: "Full detail",
            notes: "Interior requires deep cleaning. Pay particular attention to the rear passenger seats."
        )
    }

    static var custom: JobDraft {
        var draft = populated
        draft.service = "Classic interior restoration"
        return draft
    }

    static var invalid: JobDraft {
        JobDraft(title: String(repeating: "Restoration ", count: 8), notes: String(repeating: "Notes ", count: 170))
    }
}
#endif
