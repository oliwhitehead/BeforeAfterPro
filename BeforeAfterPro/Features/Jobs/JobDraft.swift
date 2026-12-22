import Foundation

struct JobDraft: Equatable {
    enum TitleIssue: Equatable {
        case required
        case tooLong
    }

    static let titleLimit = 80
    static let notesLimit = 1_000
    static let notesCounterThreshold = 900

    var title = ""
    var customerName = ""
    var service = ""
    var jobDate = Date.now
    var notes = ""

    var normalizedTitle: String { title.trimmingCharacters(in: .whitespacesAndNewlines) }
    var normalizedCustomerName: String? { Self.nonblank(customerName) }

    var normalizedServiceType: String? { Self.nonblank(service) }

    var titleIssue: TitleIssue? {
        if normalizedTitle.isEmpty { return .required }
        if normalizedTitle.count > Self.titleLimit { return .tooLong }
        return nil
    }

    var notesCount: Int { notes.count }
    var areNotesTooLong: Bool { notesCount > Self.notesLimit }

    var isValid: Bool {
        titleIssue == nil && !areNotesTooLong
    }

    private static func nonblank(_ value: String) -> String? {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
