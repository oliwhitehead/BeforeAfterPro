import Foundation
import SwiftData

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
