import SwiftUI

struct JobRowView: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    let job: Job

    var body: some View {
        let details = JobRowDetails(job: job)
        let headingLayout = dynamicTypeSize >= .xxLarge
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: AppSpacing.small))
            : AnyLayout(HStackLayout(alignment: .top, spacing: AppSpacing.small))

        AppCard(borderColor: AppColor.border.opacity(0.75)) {
            VStack(alignment: .leading, spacing: AppSpacing.small) {
                headingLayout {
                    Group {
                        if let title = details.title {
                            Text(title)
                        } else {
                            Text("Untitled job")
                        }
                    }
                    .font(AppType.headline)
                    .foregroundStyle(AppColor.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)

                    JobStatusBadge(status: job.status)
                        .fixedSize(horizontal: !dynamicTypeSize.isAccessibilitySize, vertical: true)
                }

                if let service = details.service {
                    Text(service)
                        .font(AppType.detail)
                        .foregroundStyle(AppColor.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }

                ViewThatFits(in: .horizontal) {
                    HStack {
                        referenceText(details.reference)
                            .fixedSize()
                        Spacer(minLength: AppSpacing.regular)
                        jobDate
                            .fixedSize()
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        referenceText(details.reference)
                        jobDate
                    }
                }
                .font(AppType.detail)
                .foregroundStyle(AppColor.secondaryText)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func referenceText(_ reference: String?) -> Text {
        if let reference {
            Text(reference).monospacedDigit()
        } else {
            Text("No reference assigned")
        }
    }

    private var jobDate: some View {
        Text(job.jobDate, format: .dateTime.day().month(.abbreviated).year())
    }
}

struct JobRowDetails {
    let title: String?
    let reference: String?
    let service: String?

    init(job: Job) {
        title = Self.nonblank(job.title)
        reference = Self.nonblank(job.referenceNumber)
        service = Self.nonblank(job.serviceType)
    }

    private static func nonblank(_ value: String?) -> String? {
        let text = value?.trimmingCharacters(in: .whitespacesAndNewlines)
        return text?.isEmpty == false ? text : nil
    }
}
