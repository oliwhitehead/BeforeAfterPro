import Foundation
import SwiftData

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
