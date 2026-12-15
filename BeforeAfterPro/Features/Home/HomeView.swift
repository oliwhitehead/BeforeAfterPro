import SwiftData
import SwiftUI

struct HomeView: View {
    @Query(sort: \Job.createdAt, order: .reverse) private var jobs: [Job]

    let onCreateJob: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.section) {
                WelcomeHeader(onCreateJob: onCreateJob)
                JobStatistics(
                    total: jobs.count,
                    inProgress: jobs.count { $0.status == .inProgress }
                )
                RecentJobs(jobs: jobs.prefix(3))
            }
            .frame(maxWidth: 720)
            .padding(AppSpacing.screen)
            .frame(maxWidth: .infinity)
        }
        .background(AppColor.canvas.ignoresSafeArea())
        .navigationTitle("Home")
    }
}

private struct WelcomeHeader: View {
    let onCreateJob: () -> Void

    var body: some View {
        AppCard {
            VStack(alignment: .leading, spacing: AppSpacing.regular) {
                Image(systemName: "rectangle.split.2x1")
                    .font(.title2)
                    .foregroundStyle(AppColor.accent)
                    .padding(AppSpacing.regular)
                    .background(AppColor.canvas, in: RoundedRectangle(cornerRadius: AppRadius.control))
                    .accessibilityHidden(true)

                Text("Welcome to Before & After Pro")
                    .font(AppType.hero)
                    .foregroundStyle(AppColor.text)
                    .accessibilityAddTraits(.isHeader)

                Text("Keep your jobs and before-and-after photos together.")
                    .font(AppType.body)
                    .foregroundStyle(AppColor.secondaryText)

                Button(action: onCreateJob) {
                    Label("Create New Job", systemImage: "plus")
                }
                .buttonStyle(PrimaryButtonStyle())
            }
        }
    }
}

private struct JobStatistics: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    let total: Int
    let inProgress: Int

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: AppSpacing.regular))
            : AnyLayout(HStackLayout(alignment: .top, spacing: AppSpacing.regular))

        layout {
            StatisticCard(title: "Total Jobs", count: total, symbol: "folder")
            StatisticCard(title: "In Progress", count: inProgress, symbol: "clock")
        }
    }
}

private struct StatisticCard: View {
    let title: LocalizedStringKey
    let count: Int
    let symbol: String

    var body: some View {
        AppCard {
            VStack(alignment: .leading, spacing: AppSpacing.small) {
                Image(systemName: symbol)
                    .foregroundStyle(AppColor.accent)
                    .accessibilityHidden(true)
                Text(count, format: .number)
                    .font(AppType.section.monospacedDigit())
                    .foregroundStyle(AppColor.text)
                Text(title)
                    .font(AppType.detail)
                    .foregroundStyle(AppColor.secondaryText)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

private struct RecentJobs: View {
    let jobs: ArraySlice<Job>

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.regular) {
            Text("Recent Jobs")
                .font(AppType.section)
                .foregroundStyle(AppColor.text)
                .accessibilityAddTraits(.isHeader)

            if jobs.isEmpty {
                AppCard {
                    AppEmptyState(
                        title: "No jobs yet",
                        message: "Your latest jobs will appear here.",
                        symbol: "tray"
                    )
                }
            } else {
                ForEach(jobs) { job in
                    JobSummaryRow(job: job)
                }
            }
        }
    }
}
