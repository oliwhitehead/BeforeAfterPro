import SwiftUI

struct JobStatusBadge: View {
    let status: JobStatus

    var body: some View {
        Text(status.label)
            .font(AppType.badge)
            .foregroundStyle(status == .completed ? AppColor.jobCompletedText : AppColor.inProgress)
            .padding(.horizontal, AppSpacing.regular)
            .padding(.vertical, 5)
            .background(status == .completed ? AppColor.jobCompletedFill : AppColor.jobInProgressFill, in: Capsule())
    }
}
