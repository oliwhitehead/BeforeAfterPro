import SwiftUI

extension JobStatus {
    var label: LocalizedStringKey {
        switch self {
        case .inProgress: "In Progress"
        case .completed: "Completed"
        }
    }
}

struct JobSummaryRow: View {
    let job: Job

    var body: some View {
        AppCard {
            VStack(alignment: .leading, spacing: AppSpacing.small) {
                Text(job.title)
                    .font(AppType.headline)
                    .foregroundStyle(AppColor.text)
                Text(job.createdAt, format: .dateTime.day().month().year())
                    .font(AppType.detail)
                    .foregroundStyle(AppColor.secondaryText)
                JobStatusBadge(status: job.status)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
