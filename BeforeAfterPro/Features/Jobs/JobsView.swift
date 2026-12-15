import SwiftData
import SwiftUI

struct JobsView: View {
    @Query(sort: \Job.createdAt, order: .reverse) private var jobs: [Job]
    @State private var searchText = ""
    @State private var selectedStatus: JobStatus?

    let onAddJob: () -> Void

    private var matchingJobs: [Job] {
        let search = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        return jobs.filter { job in
            (selectedStatus == nil || job.status == selectedStatus)
                && (search.isEmpty || job.title.localizedStandardContains(search))
        }
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: AppSpacing.regular) {
                Picker(selection: $selectedStatus) {
                    Text("All Jobs").tag(nil as JobStatus?)
                    ForEach(JobStatus.allCases) { status in
                        Text(status.label).tag(Optional(status))
                    }
                } label: {
                    Label("Job Status", systemImage: "line.3.horizontal.decrease.circle")
                }
                .pickerStyle(.menu)
                .frame(minHeight: 44)

                JobResults(jobs: matchingJobs, hasSavedJobs: !jobs.isEmpty)
            }
            .frame(maxWidth: 720)
            .padding(AppSpacing.screen)
            .frame(maxWidth: .infinity)
        }
        .background(AppColor.canvas.ignoresSafeArea())
        .navigationTitle("Jobs")
        .searchable(text: $searchText, prompt: "Search jobs")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(action: onAddJob) {
                    Label("Add Job", systemImage: "plus")
                }
            }
        }
    }
}

private struct JobResults: View {
    let jobs: [Job]
    let hasSavedJobs: Bool

    var body: some View {
        if jobs.isEmpty {
            AppCard {
                AppEmptyState(
                    title: hasSavedJobs ? "No matching jobs" : "No jobs yet",
                    message: hasSavedJobs
                        ? "Try a different search or job status."
                        : "Your jobs and their photo pairs will appear here.",
                    symbol: hasSavedJobs ? "magnifyingglass" : "folder"
                )
            }
        } else {
            ForEach(jobs) { job in
                JobSummaryRow(job: job)
            }
        }
    }
}
