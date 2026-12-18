import Foundation
import SwiftData

// Frozen immediately before Step 3 added the counter. Keep these declarations
// independent of changes to the application schema.
enum StepTwoSchema {
    static func makeContainer(at storeURL: URL) throws -> ModelContainer {
        let schema = Schema([Job.self, PhotoPair.self, BusinessProfile.self, Item.self])
        let configuration = ModelConfiguration(schema: schema, url: storeURL, cloudKitDatabase: .none)
        return try ModelContainer(for: schema, configurations: [configuration])
    }

    enum JobStatus: String, CaseIterable, Identifiable {
        case inProgress
        case completed

        var id: String { rawValue }
    }

    @Model
    final class Job {
        @Attribute(.unique) var id: UUID
        var title: String
        var createdAt: Date
        private var statusValue: String
        @Relationship(deleteRule: .cascade, inverse: \PhotoPair.job)
        var photoPairs: [PhotoPair] = []

        var referenceNumber: String?
        var customerName: String?
        var serviceType: String?
        var completedAt: Date?

        // Optional columns let SwiftData migrate existing rows without requiring a backfill.
        private var storedJobDate: Date?
        private var storedNotes: String?
        private var storedUpdatedAt: Date?

        var jobDate: Date {
            get { storedJobDate ?? createdAt }
            set { storedJobDate = newValue }
        }

        var notes: String {
            get { storedNotes ?? "" }
            set { storedNotes = newValue }
        }

        var updatedAt: Date {
            get { storedUpdatedAt ?? createdAt }
            set { storedUpdatedAt = newValue }
        }

        var status: JobStatus {
            get { JobStatus(rawValue: statusValue) ?? .inProgress }
            set { statusValue = newValue.rawValue }
        }

        init(id: UUID = UUID(), title: String = "", createdAt: Date = .now,
             status: JobStatus = .inProgress) {
            self.id = id
            self.title = title
            self.createdAt = createdAt
            self.statusValue = status.rawValue
            self.storedJobDate = .now
            self.storedUpdatedAt = createdAt
        }
    }

    @Model
    final class PhotoPair {
        @Attribute(.unique) var id: UUID
        var createdAt: Date
        var beforeFilename: String?
        var afterFilename: String?
        var job: Job?

        init(id: UUID = UUID(), createdAt: Date = .now) {
            self.id = id
            self.createdAt = createdAt
        }
    }

    @Model
    final class BusinessProfile {
        @Attribute(.unique) var id: UUID
        var name: String
        var email: String
        var phone: String

        init(id: UUID = UUID(), name: String = "", email: String = "", phone: String = "") {
            self.id = id
            self.name = name
            self.email = email
            self.phone = phone
        }
    }

    @Model
    final class Item {
        var timestamp: Date

        init(timestamp: Date) {
            self.timestamp = timestamp
        }
    }
}
