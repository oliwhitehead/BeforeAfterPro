import Foundation
import SwiftData
import Testing
@testable import BeforeAfterPro

@MainActor
struct NewJobSubmissionTests {
    @Test func savesTitleOnlyWithInitialValuesAndOneReference() throws {
        let container = try ModelStore.makeContainer(inMemory: true)
        let draft = JobDraft(title: "  Valet  ")
        var submission = NewJobSubmission()
        let before = Date.now
        let receipt = try submission.save(draft, in: container)
        let after = Date.now

        let context = container.mainContext
        let jobs = try context.fetch(FetchDescriptor<Job>())
        try #require(jobs.count == 1)
        let job = try #require(jobs.first)
        #expect(job.id == receipt.id)
        #expect(receipt.title == "Valet")
        #expect(job.title == receipt.title)
        #expect(job.referenceNumber == "JOB-0001")
        #expect(receipt.referenceNumber == job.referenceNumber)
        #expect(job.customerName == nil)
        #expect(job.serviceType == nil)
        #expect(job.notes.isEmpty)
        #expect(job.status == .inProgress)
        #expect(job.createdAt >= before && job.createdAt <= after)
        #expect(job.updatedAt == job.createdAt)
        #expect(job.jobDate == draft.jobDate)
        #expect(job.completedAt == nil)
        #expect(job.photoPairs.isEmpty)
        #expect(try counterValues(in: context) == [1])

        guard case let .jobs(visible) = JobLibraryFilters().results(in: jobs) else {
            Issue.record("Expected the saved job in the library.")
            return
        }
        #expect(visible.map(\.id) == [receipt.id])
    }

    @Test func invalidDraftsAndDiscardingDoNotCreateRecords() throws {
        let container = try ModelStore.makeContainer(inMemory: true)
        var submission = NewJobSubmission()
        let drafts = [
            JobDraft(title: "  \n"),
            JobDraft(title: String(repeating: "A", count: 81)),
            JobDraft(title: "Valid title", notes: String(repeating: "A", count: 1_001))
        ]

        for draft in drafts {
            #expect(throws: NewJobSubmission.SubmissionError.invalidDraft) {
                try submission.save(draft, in: container)
            }
        }

        // Opening a session and abandoning it does not call the save path.
        _ = NewJobSubmission()
        let context = ModelContext(container)
        #expect(try context.fetchCount(FetchDescriptor<Job>()) == 0)
        #expect(try counterValues(in: context).isEmpty)
    }

    @Test func sameSessionCannotResubmitButIdenticalTitlesAreAllowed() throws {
        let container = try ModelStore.makeContainer(inMemory: true)
        let draft = JobDraft(title: "Detail", customerName: " \n", service: "  ")
        var firstSession = NewJobSubmission()
        let first = try firstSession.save(draft, in: container)
        #expect(throws: NewJobSubmission.SubmissionError.alreadySaved) {
            try firstSession.save(draft, in: container)
        }

        var secondSession = NewJobSubmission()
        let second = try secondSession.save(draft, in: container)
        let context = ModelContext(container)
        let jobs = try context.fetch(FetchDescriptor<Job>())
        #expect(first.id != second.id)
        #expect(second.referenceNumber == "JOB-0002")
        #expect(jobs.count == 2)
        #expect(jobs.allSatisfy { $0.title == "Detail" && $0.customerName == nil && $0.serviceType == nil })
        #expect(try counterValues(in: context) == [2])
    }

    @Test func failedSaveCanRetryAndPreserveExistingRecordsAfterReopening() throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appendingPathComponent("NewJobSubmission.store")
        let existingID = UUID()
        let pairID = UUID()
        let selectedDate = Date(timeIntervalSince1970: 1_700_000_000)
        let draft = JobDraft(
            title: "  Interior detail  ", customerName: "  Example customer \n",
            service: " Full valet ", jobDate: selectedDate, notes: "Line one\nLine two"
        )
        let originalDraft = draft
        var submission = NewJobSubmission()

        do {
            let container = try ModelStore.makeContainer(at: url)
            let context = ModelContext(container)
            let existing = Job(id: existingID, title: "Existing")
            existing.referenceNumber = "JOB-0001"
            context.insert(existing)
            existing.photoPairs.append(PhotoPair(id: pairID))
            context.insert(JobReferenceCounter(highestIssuedNumber: 1))
            try context.save()
        }

        do {
            let schema = Schema([Job.self, PhotoPair.self, BusinessProfile.self,
                                 Item.self, JobReferenceCounter.self])
            let configuration = ModelConfiguration(
                schema: schema, url: url, allowsSave: false, cloudKitDatabase: .none
            )
            let readOnly = try ModelContainer(for: schema, configurations: [configuration])
            #expect(throws: (any Error).self) {
                try submission.save(draft, in: readOnly)
            }
            #expect(draft == originalDraft)
        }

        let receipt: CreatedJob
        do {
            let container = try ModelStore.makeContainer(at: url)
            let context = ModelContext(container)
            #expect(try context.fetchCount(FetchDescriptor<Job>()) == 1)
            #expect(try counterValues(in: context) == [1])
            receipt = try submission.save(draft, in: container)
            #expect(receipt.referenceNumber == "JOB-0002")
        }

        let reopened = try ModelStore.makeContainer(at: url)
        let context = reopened.mainContext
        let jobs = try context.fetch(FetchDescriptor<Job>())
        #expect(jobs.count == 2)
        let saved = try #require(jobs.first { $0.id == receipt.id })
        #expect(saved.title == "Interior detail")
        #expect(saved.customerName == "Example customer")
        #expect(saved.serviceType == "Full valet")
        #expect(saved.jobDate == selectedDate)
        #expect(saved.notes == draft.notes)
        #expect(saved.referenceNumber == "JOB-0002")
        let existing = try #require(jobs.first { $0.id == existingID })
        #expect(existing.title == "Existing")
        #expect(existing.referenceNumber == "JOB-0001")
        #expect(existing.photoPairs.map(\.id) == [pairID])
        #expect(existing.photoPairs.first?.job?.id == existingID)
        #expect(try counterValues(in: context) == [2])
        guard case let .jobs(visible) = JobLibraryFilters().results(in: jobs) else {
            Issue.record("Expected both jobs in the library.")
            return
        }
        #expect(visible.map(\.id) == [existingID, receipt.id])
    }

    private func counterValues(in context: ModelContext) throws -> [Int] {
        try context.fetch(FetchDescriptor<JobReferenceCounter>()).map(\.highestIssuedNumber)
    }
}
