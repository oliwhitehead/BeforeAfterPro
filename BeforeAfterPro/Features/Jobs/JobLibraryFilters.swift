import Foundation

struct JobLibraryFilters {
    enum Result {
        case emptyLibrary
        case noMatches
        case jobs([Job])
    }

    var searchText = ""
    var status: JobStatus?

    mutating func clear() {
        self = JobLibraryFilters()
    }

    func results(in jobs: [Job]) -> Result {
        guard !jobs.isEmpty else { return .emptyLibrary }

        let search = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let matches = jobs.filter { job in
            (status == nil || job.status == status)
                && (search.isEmpty || job.title.localizedStandardContains(search))
        }
        guard !matches.isEmpty else { return .noMatches }

        // jobDate is computed so older rows can fall back to createdAt.
        return .jobs(matches.sorted { first, second in
            if first.jobDate != second.jobDate {
                return first.jobDate > second.jobDate
            }
            if first.createdAt != second.createdAt {
                return first.createdAt > second.createdAt
            }
            return first.id.uuidString < second.id.uuidString
        })
    }
}
