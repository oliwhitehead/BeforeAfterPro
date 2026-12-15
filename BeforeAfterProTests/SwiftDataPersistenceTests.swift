import Foundation
import SwiftData
import Testing
@testable import BeforeAfterPro

@MainActor
struct SwiftDataPersistenceTests {
    private let container: ModelContainer

    init() throws {
        container = try ModelStore.makeContainer(inMemory: true)
    }

    @Test func createsAndSavesJob() throws {
        let configuration = try #require(container.configurations.first)
        #expect(configuration.isStoredInMemoryOnly)
        #expect(configuration.cloudKitDatabase == .none)

        let context = ModelContext(container)
        let job = Job()
        let id = job.id
        context.insert(job)
        try context.save()

        #expect(!context.hasChanges)
        let saved = try #require(ModelContext(container).fetch(FetchDescriptor<Job>()).first)
        #expect(saved.id == id)
        #expect(saved.title.isEmpty)
        #expect(saved.status == .inProgress)
        #expect(saved.photoPairs.isEmpty)
    }

    @Test func retrievesSavedJobByID() throws {
        let context = ModelContext(container)
        let createdAt = Date(timeIntervalSince1970: 1_700_000_000)
        let job = Job(title: "Exterior detail", createdAt: createdAt, status: .completed)
        let id = job.id
        context.insert(job)
        context.insert(Job(title: "Interior detail"))
        try context.save()

        let descriptor = FetchDescriptor<Job>(predicate: #Predicate { $0.id == id })
        let matches = try ModelContext(container).fetch(descriptor)
        #expect(matches.count == 1)
        let saved = try #require(matches.first)
        #expect(saved.title == "Exterior detail")
        #expect(saved.createdAt == createdAt)
        #expect(saved.status == .completed)
    }

    @Test func updatesSavedJob() throws {
        let context = ModelContext(container)
        let job = Job(title: "Initial title")
        let id = job.id
        context.insert(job)
        try context.save()

        let editContext = ModelContext(container)
        let editable = try #require(editContext.fetch(FetchDescriptor<Job>()).first)
        editable.title = "Updated title"
        editable.status = .completed
        try editContext.save()

        let saved = try #require(ModelContext(container).fetch(FetchDescriptor<Job>()).first)
        #expect(saved.id == id)
        #expect(saved.title == "Updated title")
        #expect(saved.status == .completed)
    }

    @Test func deletesSavedJob() throws {
        let context = ModelContext(container)
        let job = Job(title: "Job to delete")
        context.insert(job)
        try context.save()

        context.delete(job)
        try context.save()

        let remaining = try ModelContext(container).fetch(FetchDescriptor<Job>())
        #expect(remaining.isEmpty)
    }

    @Test func associatesMultiplePhotoPairsAndResolvesInverses() throws {
        let context = ModelContext(container)
        let job = Job(title: "Two comparisons")
        let first = PhotoPair()
        let second = PhotoPair()
        let expectedIDs: Set<UUID> = [first.id, second.id]
        let jobID = job.id
        context.insert(job)
        context.insert(first)
        context.insert(second)

        job.photoPairs.append(first)
        second.job = job
        try context.save()

        let readContext = ModelContext(container)
        let savedJob = try #require(readContext.fetch(FetchDescriptor<Job>()).first)
        let pairs = try readContext.fetch(FetchDescriptor<PhotoPair>())
        #expect(Set(savedJob.photoPairs.map(\.id)) == expectedIDs)
        #expect(Set(pairs.map(\.id)) == expectedIDs)
        #expect(pairs.allSatisfy { $0.job?.id == jobID })
    }

    @Test func deletingJobCascadesOnlyToItsOwnPhotoPairs() throws {
        let context = ModelContext(container)
        let target = Job(title: "Remove")
        let survivor = Job(title: "Keep")
        let survivorID = survivor.id
        let survivorPair = PhotoPair()
        let survivorPairID = survivorPair.id
        context.insert(target)
        context.insert(survivor)
        target.photoPairs = [PhotoPair(), PhotoPair()]
        survivor.photoPairs = [survivorPair]
        try context.save()
        let beforeDeletion = try ModelContext(container).fetch(FetchDescriptor<PhotoPair>())
        try #require(beforeDeletion.count == 3)

        context.delete(target)
        try context.save()

        let readContext = ModelContext(container)
        let jobs = try readContext.fetch(FetchDescriptor<Job>())
        let pairs = try readContext.fetch(FetchDescriptor<PhotoPair>())
        #expect(jobs.map(\.id) == [survivorID])
        #expect(pairs.map(\.id) == [survivorPairID])
        #expect(pairs.first?.job?.id == survivorID)
    }

    @Test func createsRetrievesAndUpdatesBusinessProfile() throws {
        let context = ModelContext(container)
        let profile = BusinessProfile(name: "Example Detailer")
        let id = profile.id
        context.insert(profile)
        try context.save()

        let editContext = ModelContext(container)
        let editable = try #require(editContext.fetch(FetchDescriptor<BusinessProfile>()).first)
        #expect(editable.id == id)
        #expect(editable.name == "Example Detailer")
        #expect(editable.email.isEmpty)
        #expect(editable.phone.isEmpty)
        editable.name = "Example Detailing"
        editable.email = "hello@example.com"
        editable.phone = "01234567890"
        try editContext.save()

        let saved = try #require(ModelContext(container).fetch(FetchDescriptor<BusinessProfile>()).first)
        #expect(saved.id == id)
        #expect(saved.name == "Example Detailing")
        #expect(saved.email == "hello@example.com")
        #expect(saved.phone == "01234567890")
    }

    @Test func persistsAllModelsAfterReopeningTemporaryStore() throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: directory) }

        let storeURL = directory.appendingPathComponent("SwiftDataTests.store")
        let jobID = UUID()
        let pairID = UUID()
        let profileID = UUID()

        do {
            let diskContainer = try ModelStore.makeContainer(at: storeURL)
            let configuration = try #require(diskContainer.configurations.first)
            #expect(!configuration.isStoredInMemoryOnly)
            #expect(configuration.cloudKitDatabase == .none)
            #expect(configuration.url == storeURL)

            let context = ModelContext(diskContainer)
            let job = Job(id: jobID, title: "Persisted job", status: .completed)
            let pair = PhotoPair(id: pairID)
            pair.beforeFilename = "before.jpg"
            pair.afterFilename = "after.jpg"
            context.insert(job)
            job.photoPairs.append(pair)
            context.insert(BusinessProfile(id: profileID, name: "Persisted business"))
            try context.save()
        }

        #expect(FileManager.default.fileExists(atPath: storeURL.path))
        let reopened = try ModelStore.makeContainer(at: storeURL)
        let context = ModelContext(reopened)
        let job = try #require(context.fetch(FetchDescriptor<Job>()).first)
        let pair = try #require(context.fetch(FetchDescriptor<PhotoPair>()).first)
        let profile = try #require(context.fetch(FetchDescriptor<BusinessProfile>()).first)
        #expect(job.id == jobID)
        #expect(job.title == "Persisted job")
        #expect(job.status == .completed)
        #expect(job.photoPairs.map(\.id) == [pairID])
        #expect(pair.id == pairID)
        #expect(pair.job?.id == jobID)
        #expect(pair.beforeFilename == "before.jpg")
        #expect(pair.afterFilename == "after.jpg")
        #expect(profile.id == profileID)
        #expect(profile.name == "Persisted business")
    }
}
