import Foundation
import SwiftData

struct CreatedJob: Identifiable {
    let id: UUID
    let title: String
    let referenceNumber: String
}

@MainActor
struct NewJobSubmission {
    enum SubmissionError: Error {
        case invalidDraft
        case alreadySaved
    }

    // Retries from the same sheet keep the same identity.
    private let jobID = UUID()
    private var didSave = false

    mutating func save(_ draft: JobDraft, in container: ModelContainer) throws -> CreatedJob {
        guard !didSave else { throw SubmissionError.alreadySaved }
        guard draft.isValid else { throw SubmissionError.invalidDraft }

        let request = JobReferenceService.Draft(
            id: jobID,
            title: draft.normalizedTitle,
            customerName: draft.normalizedCustomerName,
            serviceType: draft.normalizedServiceType,
            jobDate: draft.jobDate,
            notes: draft.notes
        )
        let reference = try JobReferenceService.saveNewJob(request, in: container)
        didSave = true
        return CreatedJob(id: jobID, title: request.title, referenceNumber: reference)
    }
}
