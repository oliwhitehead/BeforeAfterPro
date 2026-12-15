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
                Text(job.status.label)
                    .font(AppType.badge)
                    .foregroundStyle(job.status == .completed ? AppColor.success : AppColor.accent)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
