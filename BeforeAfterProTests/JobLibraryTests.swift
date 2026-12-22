import Foundation
import Testing
@testable import BeforeAfterPro

@MainActor
struct JobLibraryTests {
    @Test func sortsByJobDateThenCreationDateThenUUID() throws {
        let firstID = try #require(UUID(uuidString: "00000000-0000-0000-0000-000000000001"))
        let secondID = try #require(UUID(uuidString: "00000000-0000-0000-0000-000000000002"))
        let first = Job(id: firstID, title: "Same title", createdAt: Date(timeIntervalSince1970: 20))
        let second = Job(id: secondID, title: "Same title", createdAt: first.createdAt)
        let earlierCreation = Job(title: "Earlier creation", createdAt: Date(timeIntervalSince1970: 10))
        let earlierJobDate = Job(title: "Earlier job date", createdAt: Date(timeIntervalSince1970: 40))
        first.referenceNumber = "JOB-0001"
        second.referenceNumber = "JOB-0002"
        for job in [first, second, earlierCreation] {
            job.jobDate = Date(timeIntervalSince1970: 30)
        }
        earlierJobDate.jobDate = Date(timeIntervalSince1970: 25)

        let filters = JobLibraryFilters()
        let jobs = [earlierJobDate, second, earlierCreation, first]
        guard case .jobs(let displayed) = filters.results(in: jobs),
              case .jobs(let reversed) = filters.results(in: Array(jobs.reversed())) else {
            Issue.record("Expected saved jobs in both orders.")
            return
        }
        #expect(displayed.map(\.id) == [firstID, secondID, earlierCreation.id, earlierJobDate.id])
        #expect(reversed.map(\.id) == displayed.map(\.id))
        #expect(displayed.prefix(2).compactMap(\.referenceNumber) == ["JOB-0001", "JOB-0002"])
    }

    @Test func combinesTitleSearchWithStatusAndClearsBoth() {
        let completed = Job(title: "Golf Detail", status: .completed)
        let active = Job(title: "Golf Maintenance")
        let unrelated = Job(title: "BMW", status: .completed)
        unrelated.customerName = "Golf Customer"
        unrelated.referenceNumber = "GOLF-123"
        unrelated.serviceType = "Golf Detail"
        unrelated.notes = "Golf"
        let jobs = [completed, active, unrelated]
        var filters = JobLibraryFilters(searchText: "  gOLF ", status: .completed)

        guard case .jobs(let filtered) = filters.results(in: jobs) else {
            Issue.record("Expected a matching completed job.")
            return
        }
        #expect(filtered.map(\.id) == [completed.id])

        filters.clear()
        #expect(filters.searchText.isEmpty)
        #expect(filters.status == nil)
        guard case .jobs(let unfiltered) = filters.results(in: jobs) else {
            Issue.record("Expected all saved jobs after clearing filters.")
            return
        }
        #expect(Set(unfiltered.map(\.id)) == Set(jobs.map(\.id)))
    }

    @Test func distinguishesEmptyLibraryFromNoMatches() {
        let filters = JobLibraryFilters(searchText: "Missing")
        if case .emptyLibrary = filters.results(in: []) {
        } else {
            Issue.record("Expected an empty library with no saved jobs.")
        }
        if case .noMatches = filters.results(in: [Job(title: "Golf")]) {
        } else {
            Issue.record("Expected no matches with a saved job present.")
        }
    }

    @Test func rowDetailsHandleBlankAndMissingFields() {
        let job = Job(title: "  \n")
        job.referenceNumber = "  "
        let missing = JobRowDetails(job: job)
        #expect(missing.title == nil)
        #expect(missing.reference == nil)
        #expect(missing.service == nil)

        job.title = "  A long title for a detailed restoration job  "
        job.referenceNumber = " JOB-0001 "
        job.serviceType = " Full detail "
        let present = JobRowDetails(job: job)
        #expect(present.title == "A long title for a detailed restoration job")
        #expect(present.reference == "JOB-0001")
        #expect(present.service == "Full detail")
    }
}
