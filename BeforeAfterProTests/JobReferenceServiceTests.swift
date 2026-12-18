import Foundation
import SwiftData
import Testing
@testable import BeforeAfterPro

@MainActor
struct JobReferenceServiceTests {
    @Test func formatsReferences() {
        #expect(JobReferenceService.format(1) == "JOB-0001")
        #expect(JobReferenceService.format(15) == "JOB-0015")
        #expect(JobReferenceService.format(127) == "JOB-0127")
        #expect(JobReferenceService.format(1050) == "JOB-1050")
        #expect(JobReferenceService.format(9999) == "JOB-9999")
        #expect(JobReferenceService.format(10000) == "JOB-10000")
    }

    @Test func draftsAndRepeatedSavesKeepOneSequentialReferencePerJob() throws {
        let container = try ModelStore.makeContainer(inMemory: true)
        let cancelledDraft = JobReferenceService.Draft(title: "Cancelled")
        let context = ModelContext(container)
        context.autosaveEnabled = false
        context.insert(BusinessProfile(name: "Pending business"))

        let draft = JobReferenceService.Draft(title: "First", customerName: "Customer")
        #expect(try JobReferenceService.saveNewJob(draft, in: container) == "JOB-0001")
        #expect(throws: JobReferenceService.AllocationError.duplicateJobID) {
            try JobReferenceService.saveNewJob(draft, in: container)
        }
        for number in 2...12 {
            let next = JobReferenceService.Draft(title: "Job \(number)")
            #expect(try JobReferenceService.saveNewJob(next, in: container) == JobReferenceService.format(number))
        }

        let reader = ModelContext(container)
        let jobs = try reader.fetch(FetchDescriptor<Job>())
        #expect(jobs.count == 12)
        #expect(Set(jobs.compactMap(\.referenceNumber)).count == 12)
        #expect(jobs.first { $0.id == draft.id }?.customerName == "Customer")
        #expect(!jobs.contains { $0.id == cancelledDraft.id })
        #expect(try reader.fetchCount(FetchDescriptor<BusinessProfile>()) == 0)
        #expect(context.hasChanges)
        try context.save()
        #expect(try ModelContext(container).fetchCount(FetchDescriptor<BusinessProfile>()) == 1)
    }

    @Test func deletionAndReopeningNeverReuseReferences() throws {
        try withTemporaryStore { url in
            do {
                let container = try ModelStore.makeContainer(at: url)
                for number in 1...3 {
                    #expect(try JobReferenceService.saveNewJob(.init(title: "Job \(number)"), in: container)
                            == JobReferenceService.format(number))
                }
                let context = ModelContext(container)
                let jobs = try context.fetch(FetchDescriptor<Job>())
                context.delete(try #require(jobs.first { $0.referenceNumber == "JOB-0002" }))
                try context.save()
                #expect(try JobReferenceService.saveNewJob(.init(title: "Fourth"), in: container) == "JOB-0004")

                let nextContext = ModelContext(container)
                let nextJobs = try nextContext.fetch(FetchDescriptor<Job>())
                nextContext.delete(try #require(nextJobs.first { $0.referenceNumber == "JOB-0004" }))
                try nextContext.save()
                #expect(try JobReferenceService.saveNewJob(.init(title: "Fifth"), in: container) == "JOB-0005")

                let finalContext = ModelContext(container)
                for job in try finalContext.fetch(FetchDescriptor<Job>()) {
                    finalContext.delete(job)
                }
                try finalContext.save()
                #expect(try finalContext.fetchCount(FetchDescriptor<Job>()) == 0)
            }

            let reopened = try ModelStore.makeContainer(at: url)
            try JobReferenceService.prepareStore(in: reopened)
            #expect(try JobReferenceService.saveNewJob(.init(title: "After restart"), in: reopened) == "JOB-0006")
            let counters = try ModelContext(reopened).fetch(FetchDescriptor<JobReferenceCounter>())
            #expect(counters.map(\.highestIssuedNumber) == [6])
        }
    }

    @Test func preparesExistingJobsInDateAndUUIDOrder() throws {
        let container = try ModelStore.makeContainer(inMemory: true)
        let context = ModelContext(container)
        let existing = Job(title: "Existing")
        existing.referenceNumber = "JOB-9999"
        let oldDate = Date(timeIntervalSince1970: 10)
        let laterDate = Date(timeIntervalSince1970: 20)
        let lower = Job(id: try #require(UUID(uuidString: "00000000-0000-0000-0000-000000000001")),
                        title: "Lower UUID", createdAt: laterDate)
        let higher = Job(id: try #require(UUID(uuidString: "00000000-0000-0000-0000-000000000002")),
                         title: "Higher UUID", createdAt: laterDate)
        let oldest = Job(title: "Oldest", createdAt: oldDate)
        for job in [higher, existing, lower, oldest] {
            context.insert(job)
        }
        try context.save()

        try JobReferenceService.prepareStore(in: container)
        try JobReferenceService.prepareStore(in: container)
        let jobs = try ModelContext(container).fetch(FetchDescriptor<Job>())
        let references = Dictionary(uniqueKeysWithValues: jobs.map { ($0.title, $0.referenceNumber) })
        #expect(references == [
            "Existing": "JOB-9999", "Oldest": "JOB-10000",
            "Lower UUID": "JOB-10001", "Higher UUID": "JOB-10002"
        ])
        #expect(try JobReferenceService.saveNewJob(.init(title: "Next"), in: container) == "JOB-10003")
    }

    @Test func conflictingReferencesLeaveStoreUntouched() throws {
        let container = try ModelStore.makeContainer(inMemory: true)
        let context = ModelContext(container)
        let first = Job(title: "First")
        let second = Job(title: "Second")
        first.referenceNumber = "JOB-0002"
        second.referenceNumber = "JOB-0002"
        for job in [first, second, Job(title: "Missing")] {
            context.insert(job)
        }
        try context.save()

        #expect(throws: JobReferenceService.AllocationError.conflictingReferences) {
            try JobReferenceService.prepareStore(in: container)
        }
        #expect(throws: JobReferenceService.AllocationError.conflictingReferences) {
            try JobReferenceService.saveNewJob(.init(title: "New job"), in: container)
        }
        let reader = ModelContext(container)
        let jobs = try reader.fetch(FetchDescriptor<Job>())
        #expect(jobs.count == 3)
        #expect(jobs.filter { $0.referenceNumber == "JOB-0002" }.count == 2)
        #expect(jobs.first { $0.title == "Missing" }?.referenceNumber == nil)
        #expect(try reader.fetchCount(FetchDescriptor<JobReferenceCounter>()) == 0)
    }

    @Test func failedSwiftDataSaveLeavesJobAndCounterUnchanged() throws {
        try withTemporaryStore { url in
            do {
                let container = try ModelStore.makeContainer(at: url)
                #expect(try JobReferenceService.saveNewJob(.init(title: "First"), in: container) == "JOB-0001")
            }

            let draft = JobReferenceService.Draft(title: "Retry")
            do {
                let schema = Schema([Job.self, PhotoPair.self, BusinessProfile.self,
                                     Item.self, JobReferenceCounter.self])
                let configuration = ModelConfiguration(
                    schema: schema, url: url, allowsSave: false, cloudKitDatabase: .none
                )
                let readOnly = try ModelContainer(for: schema, configurations: [configuration])
                #expect(throws: (any Error).self) {
                    try JobReferenceService.saveNewJob(draft, in: readOnly)
                }
            }

            let reopened = try ModelStore.makeContainer(at: url)
            let context = ModelContext(reopened)
            #expect(try context.fetchCount(FetchDescriptor<Job>()) == 1)
            let counters = try context.fetch(FetchDescriptor<JobReferenceCounter>())
            #expect(counters.map(\.highestIssuedNumber) == [1])
            #expect(try JobReferenceService.saveNewJob(draft, in: reopened) == "JOB-0002")
        }
    }

    @Test func migratesMilestoneOneStoreAndPreparesReferences() throws {
        try withTemporaryStore { url in
            let id = UUID()
            let pairID = UUID()
            let date = Date(timeIntervalSince1970: 100)
            do {
                let old = try MilestoneOneSchema.makeContainer(at: url)
                let context = ModelContext(old)
                let job = MilestoneOneSchema.Job(id: id, title: "Milestone 1", createdAt: date, status: .completed)
                context.insert(job)
                job.photoPairs.append(MilestoneOneSchema.PhotoPair(id: pairID))
                try context.save()
            }

            let container = try ModelStore.makeContainer(at: url)
            try JobReferenceService.prepareStore(in: container)
            let job = try #require(ModelContext(container).fetch(FetchDescriptor<Job>()).first)
            #expect(job.id == id)
            #expect(job.title == "Milestone 1")
            #expect(job.createdAt == date)
            #expect(job.status == .completed)
            #expect(job.completedAt == nil)
            #expect(job.photoPairs.map(\.id) == [pairID])
            #expect(job.photoPairs.first?.job?.id == id)
            #expect(job.referenceNumber == "JOB-0001")
        }
    }

    @Test func migratesStepTwoStoreWithoutChangingRecordsOrValidReferences() throws {
        try withTemporaryStore { url in
            let referencedID = UUID()
            let missingID = UUID()
            let pairID = UUID()
            let profileID = UUID()
            let date = Date(timeIntervalSince1970: 200)
            do {
                let old = try StepTwoSchema.makeContainer(at: url)
                let context = ModelContext(old)
                let job = StepTwoSchema.Job(id: referencedID, title: "Step 2", createdAt: date, status: .completed)
                job.referenceNumber = "JOB-0042"
                job.customerName = "Existing customer"
                job.serviceType = "Exterior detail"
                job.notes = "Existing notes"
                job.jobDate = date
                job.updatedAt = date
                job.completedAt = date
                context.insert(job)
                job.photoPairs.append(StepTwoSchema.PhotoPair(id: pairID))
                context.insert(StepTwoSchema.Job(id: missingID, title: "Without reference"))
                context.insert(StepTwoSchema.BusinessProfile(id: profileID, name: "Existing business"))
                context.insert(StepTwoSchema.Item(timestamp: date))
                try context.save()
            }

            let container = try ModelStore.makeContainer(at: url)
            try JobReferenceService.prepareStore(in: container)
            let context = ModelContext(container)
            let jobs = try context.fetch(FetchDescriptor<Job>())
            #expect(jobs.count == 2)
            let job = try #require(jobs.first { $0.id == referencedID })
            #expect(job.title == "Step 2")
            #expect(job.status == .completed)
            #expect(job.createdAt == date)
            #expect(job.customerName == "Existing customer")
            #expect(job.serviceType == "Exterior detail")
            #expect(job.notes == "Existing notes")
            #expect(job.jobDate == date)
            #expect(job.updatedAt == date)
            #expect(job.completedAt == date)
            #expect(job.photoPairs.map(\.id) == [pairID])
            #expect(job.photoPairs.first?.job?.id == referencedID)
            #expect(job.referenceNumber == "JOB-0042")
            #expect(jobs.first { $0.id == missingID }?.referenceNumber == "JOB-0043")
            #expect(try context.fetch(FetchDescriptor<BusinessProfile>()).first?.id == profileID)
            #expect(try context.fetch(FetchDescriptor<Item>()).first?.timestamp == date)
        }
    }

    private func withTemporaryStore(_ operation: (URL) throws -> Void) throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: directory) }
        try operation(directory.appendingPathComponent("JobReferenceTests.store"))
    }
}
