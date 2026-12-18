import Foundation
import SwiftData

// Frozen model declarations from checkpoint c13c2a3. Keep their entity names,
// attributes and relationships independent of future application model changes.
enum MilestoneOneSchema {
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
