import Foundation
import SwiftData
import Testing
@testable import BeforeAfterPro

@MainActor
struct JobModelExpansionTests {
    @Test func newJobDefaults() {
        let beforeCreation = Date.now
        let job = Job()
        let afterCreation = Date.now

        #expect(job.referenceNumber == nil)
        #expect(job.customerName == nil)
        #expect(job.serviceType == nil)
        #expect(job.jobDate >= beforeCreation)
        #expect(job.jobDate <= afterCreation)
        #expect(job.notes.isEmpty)
        #expect(job.updatedAt == job.createdAt)
        #expect(job.completedAt == nil)
    }

    @Test func savesNewFieldsAndSupportsClearingOptionalValues() throws {
        let container = try ModelStore.makeContainer(inMemory: true)
        let context = ModelContext(container)
        let job = Job(title: "Interior detail")
        let id = job.id
        let fields = JobFields()
        fields.apply(to: job)
        context.insert(job)
        try context.save()

        let editContext = ModelContext(container)
        let saved = try #require(editContext.fetch(FetchDescriptor<Job>()).first)
        #expect(saved.id == id)
        fields.expectValues(in: saved)

        saved.referenceNumber = nil
        saved.customerName = nil
        saved.serviceType = nil
        saved.completedAt = nil
        try editContext.save()

        let cleared = try #require(ModelContext(container).fetch(FetchDescriptor<Job>()).first)
        #expect(cleared.id == id)
        #expect(cleared.referenceNumber == nil)
        #expect(cleared.customerName == nil)
        #expect(cleared.serviceType == nil)
        #expect(cleared.completedAt == nil)
        #expect(cleared.jobDate == fields.jobDate)
        #expect(cleared.notes == fields.notes)
        #expect(cleared.updatedAt == fields.updatedAt)
    }

    @Test func newFieldsSurviveReopeningDiskStore() throws {
        try withTemporaryStore { storeURL in
            let id = UUID()
            let fields = JobFields()
            do {
                let container = try ModelStore.makeContainer(at: storeURL)
                let context = ModelContext(container)
                let job = Job(id: id, title: "Saved detail")
                fields.apply(to: job)
                context.insert(job)
                try context.save()
            }

            let reopened = try ModelStore.makeContainer(at: storeURL)
            let job = try #require(ModelContext(reopened).fetch(FetchDescriptor<Job>()).first)
            #expect(job.id == id)
            fields.expectValues(in: job)
        }
    }

    @Test func migratesCheckpointStoreAndPreservesAllEntities() throws {
        try withTemporaryStore { storeURL in
            let completedID = UUID()
            let activeID = UUID()
            let pairID = UUID()
            let profileID = UUID()
            let completedDate = Date(timeIntervalSince1970: 1_700_000_000)
            let activeDate = Date(timeIntervalSince1970: 1_700_100_000)

            do {
                let oldContainer = try MilestoneOneSchema.makeContainer(at: storeURL)
                let context = ModelContext(oldContainer)
                let completed = MilestoneOneSchema.Job(
                    id: completedID, title: "Completed detail", createdAt: completedDate, status: .completed
                )
                let active = MilestoneOneSchema.Job(
                    id: activeID, title: "Active detail", createdAt: activeDate
                )
                let pair = MilestoneOneSchema.PhotoPair(id: pairID, createdAt: completedDate)
                pair.beforeFilename = "checkpoint-before.jpg"
                pair.afterFilename = "checkpoint-after.jpg"
                context.insert(completed)
                completed.photoPairs.append(pair)
                context.insert(active)
                context.insert(MilestoneOneSchema.BusinessProfile(
                    id: profileID, name: "Checkpoint business", email: "test@example.com", phone: "01234567890"
                ))
                context.insert(MilestoneOneSchema.Item(timestamp: activeDate))
                try context.save()
            }

            try #require(FileManager.default.fileExists(atPath: storeURL.path))
            let migrated = try ModelStore.makeContainer(at: storeURL)
            let context = ModelContext(migrated)
            let jobs = try context.fetch(FetchDescriptor<Job>())
            #expect(jobs.count == 2)
            let completed = try #require(jobs.first { $0.id == completedID })
            let active = try #require(jobs.first { $0.id == activeID })
            #expect(completed.title == "Completed detail")
            #expect(completed.createdAt == completedDate)
            #expect(completed.status == .completed)
            #expect(active.title == "Active detail")
            #expect(active.createdAt == activeDate)
            #expect(active.status == .inProgress)
            #expect(active.photoPairs.isEmpty)

            for job in jobs {
                #expect(job.referenceNumber == nil)
                #expect(job.customerName == nil)
                #expect(job.serviceType == nil)
                #expect(job.jobDate == job.createdAt)
                #expect(job.notes.isEmpty)
                #expect(job.updatedAt == job.createdAt)
                #expect(job.completedAt == nil)
            }

            #expect(completed.photoPairs.map(\.id) == [pairID])
            let pair = try #require(context.fetch(FetchDescriptor<PhotoPair>()).first)
            #expect(pair.id == pairID)
            #expect(pair.createdAt == completedDate)
            #expect(pair.job?.id == completedID)
            #expect(pair.beforeFilename == "checkpoint-before.jpg")
            #expect(pair.afterFilename == "checkpoint-after.jpg")

            let profile = try #require(context.fetch(FetchDescriptor<BusinessProfile>()).first)
            #expect(profile.id == profileID)
            #expect(profile.name == "Checkpoint business")
            #expect(profile.email == "test@example.com")
            #expect(profile.phone == "01234567890")
            let item = try #require(context.fetch(FetchDescriptor<Item>()).first)
            #expect(item.timestamp == activeDate)
        }
    }

    private func withTemporaryStore(_ operation: (URL) throws -> Void) throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: directory) }
        try operation(directory.appendingPathComponent("JobModelTests.store"))
    }

    @MainActor
    private struct JobFields {
        let referenceNumber = "TEST-104"
        let customerName = "Example customer"
        let serviceType = "Interior detail"
        let jobDate = Date(timeIntervalSince1970: 1_700_000_000)
        let notes = "Example notes"
        let updatedAt = Date(timeIntervalSince1970: 1_700_050_000)
        let completedAt = Date(timeIntervalSince1970: 1_700_100_000)

        func apply(to job: Job) {
            job.referenceNumber = referenceNumber
            job.customerName = customerName
            job.serviceType = serviceType
            job.jobDate = jobDate
            job.notes = notes
            job.updatedAt = updatedAt
            job.completedAt = completedAt
        }

        func expectValues(in job: Job) {
            #expect(job.referenceNumber == referenceNumber)
            #expect(job.customerName == customerName)
            #expect(job.serviceType == serviceType)
            #expect(job.jobDate == jobDate)
            #expect(job.notes == notes)
            #expect(job.updatedAt == updatedAt)
            #expect(job.completedAt == completedAt)
        }
    }
}
