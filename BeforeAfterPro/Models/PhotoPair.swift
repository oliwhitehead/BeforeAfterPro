import Foundation
import SwiftData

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
