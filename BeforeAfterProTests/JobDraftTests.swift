import Foundation
import SwiftData
import Testing
@testable import BeforeAfterPro

@MainActor
struct JobDraftTests {
    @Test func defaultDraftStartsEmptyWithTodaysDate() {
        let draft = JobDraft()
        #expect(draft.title.isEmpty)
        #expect(draft.customerName.isEmpty)
        #expect(draft.service.isEmpty)
        #expect(Calendar.current.isDateInToday(draft.jobDate))
        #expect(draft.notes.isEmpty)
        #expect(draft.titleIssue == .required)
        #expect(!draft.isValid)
    }

    @Test func titleIsTrimmedAndLimitsCountSwiftCharacters() {
        var draft = JobDraft(title: "  \n ")
        #expect(draft.titleIssue == .required)
        draft.title = "  BMW 3 Series\n"
        #expect(draft.normalizedTitle == "BMW 3 Series")
        #expect(draft.isValid)

        let character = "👩🏽‍🔧"
        draft.title = " " + String(repeating: character, count: 80) + " "
        #expect(draft.isValid)
        draft.title = draft.normalizedTitle + character
        #expect(draft.titleIssue == .tooLong)
        #expect(!draft.isValid)
        #expect(draft.normalizedTitle.count == 81)
    }

    @Test func notesValidateMultilineTextWithoutTruncation() {
        var draft = JobDraft(title: "Detail", notes: String(repeating: "A\n", count: 500))
        #expect(draft.notesCount == 1_000)
        #expect(draft.isValid)
        draft.notes += "!"
        #expect(draft.notesCount == 1_001)
        #expect(draft.areNotesTooLong)
        #expect(!draft.isValid)
        #expect(draft.notes.hasSuffix("!"))
    }

    @Test func optionalCustomerIsTrimmedAndBlankBecomesNil() {
        var draft = JobDraft(title: "Detail")
        #expect(draft.normalizedCustomerName == nil)
        draft.customerName = " \n "
        #expect(draft.normalizedCustomerName == nil)
        draft.customerName = "  James Example\n"
        #expect(draft.normalizedCustomerName == "James Example")
        #expect(draft.isValid)
    }

    @Test func serviceIsOptionalAndTrimmed() {
        var draft = JobDraft(title: "Detail")
        #expect(draft.normalizedServiceType == nil)
        #expect(draft.isValid)
        draft.service = "   "
        #expect(draft.normalizedServiceType == nil)
        #expect(draft.isValid)
        draft.service = "  Interior restoration\n"
        #expect(draft.normalizedServiceType == "Interior restoration")
        #expect(draft.isValid)
    }

    @Test func changeDetectionComparesAllValuesToInitialSnapshot() {
        let original = JobDraft(jobDate: Date(timeIntervalSince1970: 100))
        var draft = original
        #expect(draft == original)
        draft.jobDate = original.jobDate.addingTimeInterval(86_400)
        #expect(draft != original)
        draft.jobDate = original.jobDate
        draft.title = "Restoration"
        draft.customerName = "James Example"
        draft.service = "Seat restoration"
        draft.notes = "Rear seats"
        #expect(draft != original)
        draft.title = ""
        draft.customerName = ""
        draft.service = ""
        draft.notes = ""
        #expect(draft == original)
    }

    @Test func discardingDraftLeavesStoreEmptyAndNextReferenceAvailable() throws {
        let container = try ModelStore.makeContainer(inMemory: true)
        do {
            var draft = JobDraft()
            draft.title = "Discard this"
            draft.notes = "Temporary"
            #expect(draft.isValid)
        }

        let reopened = JobDraft()
        #expect(reopened.title.isEmpty)
        #expect(reopened.notes.isEmpty)
        let context = ModelContext(container)
        #expect(try context.fetchCount(FetchDescriptor<Job>()) == 0)
        #expect(try context.fetchCount(FetchDescriptor<JobReferenceCounter>()) == 0)
        #expect(try JobReferenceService.saveNewJob(.init(title: "Independent test job"), in: container) == "JOB-0001")
    }
}
