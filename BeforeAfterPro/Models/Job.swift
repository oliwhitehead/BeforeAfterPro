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
