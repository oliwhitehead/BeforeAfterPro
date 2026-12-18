import SwiftData

@Model
final class JobReferenceCounter {
    @Attribute(.unique) private var key = "job-reference"
    var highestIssuedNumber: Int

    init(highestIssuedNumber: Int = 0) {
        self.highestIssuedNumber = highestIssuedNumber
    }
}
