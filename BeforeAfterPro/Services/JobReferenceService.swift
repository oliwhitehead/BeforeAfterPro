import Foundation
import SwiftData

@MainActor
enum JobReferenceService {
    struct Draft {
        let id: UUID
        var title: String
        var customerName: String?
        var serviceType: String?
        var jobDate: Date
        var notes: String

        init(id: UUID = UUID(), title: String, customerName: String? = nil,
             serviceType: String? = nil, jobDate: Date = .now, notes: String = "") {
            self.id = id
            self.title = title
            self.customerName = customerName
            self.serviceType = serviceType
            self.jobDate = jobDate
            self.notes = notes
        }
    }

    enum AllocationError: LocalizedError, Equatable {
        case duplicateJobID
        case conflictingReferences
        case invalidCounter
        case exhausted

        var errorDescription: String? {
            switch self {
            case .duplicateJobID: "A job with this identifier already exists."
            case .conflictingReferences: "Existing jobs have conflicting reference numbers."
            case .invalidCounter: "The job reference counter is invalid."
            case .exhausted: "No more job reference numbers are available."
            }
        }
    }

    static func format(_ number: Int) -> String {
        precondition(number > 0, "Job reference numbers start at 1.")
        let digits = String(number)
        return "JOB-" + String(repeating: "0", count: max(0, 4 - digits.count)) + digits
    }

    static func prepareStore(in container: ModelContainer) throws {
        try withContext(in: container) { context in
            let jobs = try context.fetch(FetchDescriptor<Job>())
            var sequence = try ReferenceSequence(jobs: jobs, context: context)
            let missing = jobs.filter { Self.isMissing($0.referenceNumber) }.sorted { first, second in
                if first.createdAt == second.createdAt {
                    return first.id.uuidString < second.id.uuidString
                }
                return first.createdAt < second.createdAt
            }
            for job in missing {
                job.referenceNumber = try sequence.allocate()
            }
            sequence.persistCounter(in: context)
        }
    }

    // A value draft keeps its UUID across retries and has no SwiftData side effects.
    @discardableResult
    static func saveNewJob(_ draft: Draft, in container: ModelContainer) throws -> String {
        try withContext(in: container) { context in
            let jobs = try context.fetch(FetchDescriptor<Job>())
            guard !jobs.contains(where: { $0.id == draft.id }) else {
                throw AllocationError.duplicateJobID
            }

            var sequence = try ReferenceSequence(jobs: jobs, context: context)
            let reference = try sequence.allocate()
            let job = Job(id: draft.id, title: draft.title)
            job.referenceNumber = reference
            job.customerName = draft.customerName
            job.serviceType = draft.serviceType
            job.jobDate = draft.jobDate
            job.notes = draft.notes
            context.insert(job)
            sequence.persistCounter(in: context)
            return reference
        }
    }

    // Both entry points run synchronously on the main actor. This separate
    // context commits or rolls back only the numbering operation.
    private static func withContext<Result>(
        in container: ModelContainer, _ operation: (ModelContext) throws -> Result
    ) throws -> Result {
        let context = ModelContext(container)
        context.autosaveEnabled = false
        do {
            let result = try operation(context)
            if context.hasChanges {
                try context.save()
            }
            return result
        } catch {
            context.rollback()
            throw error
        }
    }

    private static func isMissing(_ reference: String?) -> Bool {
        reference?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true
    }

    private struct ReferenceSequence {
        private let counter: JobReferenceCounter?
        private var highest: Int
        private var usedReferences: Set<String> = []

        init(jobs: [Job], context: ModelContext) throws {
            let counters = try context.fetch(FetchDescriptor<JobReferenceCounter>())
            guard counters.count <= 1, (counters.first?.highestIssuedNumber ?? 0) >= 0 else {
                throw AllocationError.invalidCounter
            }
            counter = counters.first
            highest = counter?.highestIssuedNumber ?? 0

            var usedNumbers: Set<Int> = []
            for job in jobs {
                guard let reference = job.referenceNumber, !JobReferenceService.isMissing(reference) else {
                    continue
                }
                guard usedReferences.insert(reference).inserted else {
                    throw AllocationError.conflictingReferences
                }
                if let number = try Self.parseNumber(from: reference) {
                    guard usedNumbers.insert(number).inserted else {
                        throw AllocationError.conflictingReferences
                    }
                    highest = max(highest, number)
                }
            }
        }

        mutating func allocate() throws -> String {
            while highest < Int.max {
                highest += 1
                let reference = JobReferenceService.format(highest)
                if usedReferences.insert(reference).inserted {
                    return reference
                }
            }
            throw AllocationError.exhausted
        }

        func persistCounter(in context: ModelContext) {
            if let counter {
                if counter.highestIssuedNumber != highest {
                    counter.highestIssuedNumber = highest
                }
            } else {
                context.insert(JobReferenceCounter(highestIssuedNumber: highest))
            }
        }

        private static func parseNumber(from reference: String) throws -> Int? {
            guard reference.hasPrefix("JOB-") else { return nil }
            let digits = reference.dropFirst(4).utf8
            guard digits.count >= 4, digits.allSatisfy({ (48...57).contains($0) }) else {
                return nil
            }
            guard let number = Int(reference.dropFirst(4)) else {
                throw AllocationError.exhausted
            }
            return number > 0 ? number : nil
        }
    }
}
