import SwiftData
import SwiftUI
import UIKit

struct JobsView: View {
    @Query private var jobs: [Job]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var filters: JobLibraryFilters
    @State private var isSearchPresented = false
    @State private var isKeyboardVisible = false
    @State private var pendingScrollID: UUID?

    let createdJob: CreatedJob?
    let onDismissCreatedJob: (UUID) -> Void
    let onAddJob: () -> Void

    init(
        initialFilters: JobLibraryFilters = JobLibraryFilters(),
        createdJob: CreatedJob? = nil,
        onDismissCreatedJob: @escaping (UUID) -> Void = { _ in },
        onAddJob: @escaping () -> Void
    ) {
        _filters = State(initialValue: initialFilters)
        self.createdJob = createdJob
        self.onDismissCreatedJob = onDismissCreatedJob
        self.onAddJob = onAddJob
    }

    var body: some View {
        let savedJobs = jobs

        Group {
            if _jobs.fetchError != nil {
                ScrollView {
                    AppCard {
                        AppEmptyState(
                            title: "Jobs unavailable",
                            message: "Your saved jobs couldn’t be loaded. Try reopening the app.",
                            symbol: "exclamationmark.circle"
                        )
                    }
                    .padding(AppSpacing.screen)
                }
            } else if savedJobs.isEmpty {
                EmptyJobsLibrary(onAddJob: onAddJob)
            } else {
                ScrollViewReader { scroll in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: AppSpacing.regular) {
                            JobStatusFilter(selection: $filters.status)
                            JobResults(result: filters.results(in: savedJobs)) {
                                filters.clear()
                            }
                        }
                        .frame(maxWidth: 720)
                        .padding(AppSpacing.screen)
                        .frame(maxWidth: .infinity)
                    }
                    .scrollDismissesKeyboard(.interactively)
                    .safeAreaInset(edge: .bottom, spacing: 0) {
                        if isSearchPresented && isKeyboardVisible {
                            KeyboardDismissRow {
                                UIApplication.shared.sendAction(
                                    #selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil
                                )
                            }
                        }
                    }
                    .searchable(
                        text: $filters.searchText,
                        isPresented: $isSearchPresented,
                        placement: .navigationBarDrawer(displayMode: .always),
                        prompt: "Search jobs"
                    )
                    .safeAreaInset(edge: .top, spacing: 0) {
                        if let createdJob {
                            JobCreatedBanner(job: createdJob) { onDismissCreatedJob(createdJob.id) }
                                .transition(.asymmetric(insertion: .identity, removal: .opacity))
                        }
                    }
                    .task(id: readyToReveal(in: savedJobs)) {
                        guard let id = readyToReveal(in: savedJobs) else { return }
                        await Task.yield()
                        guard !Task.isCancelled, pendingScrollID == id else { return }
                        withAnimation(reduceMotion ? nil : .default) {
                            scroll.scrollTo(id, anchor: .center)
                        }
                        pendingScrollID = nil
                    }
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
            isKeyboardVisible = true
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
            isKeyboardVisible = false
        }
        .onChange(of: createdJob?.id, initial: true) { _, id in
            guard let id else { return }
            isSearchPresented = false
            filters.clear()
            pendingScrollID = id
        }
        .background(AppColor.canvas.ignoresSafeArea())
        .navigationTitle("Jobs")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(action: onAddJob) {
                    Label("Add Job", systemImage: "plus")
                }
            }
        }
    }

    private func readyToReveal(in jobs: [Job]) -> UUID? {
        guard let pendingScrollID, jobs.contains(where: { $0.id == pendingScrollID }) else {
            return nil
        }
        return pendingScrollID
    }
}

private struct JobCreatedBanner: View {
    let job: CreatedJob
    let onDismiss: () -> Void

    var body: some View {
        AppCard {
            HStack(alignment: .top, spacing: AppSpacing.regular) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(AppColor.success)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Job created")
                        .font(AppType.headline)
                        .foregroundStyle(AppColor.text)
                    Text("\(job.title) · \(job.referenceNumber)")
                        .font(AppType.detail)
                        .foregroundStyle(AppColor.secondaryText)
                }
                .accessibilityElement(children: .combine)
                .frame(maxWidth: .infinity, alignment: .leading)

                Button(action: onDismiss) {
                    Label("Dismiss confirmation", systemImage: "xmark")
                        .labelStyle(.iconOnly)
                        .font(AppType.badge)
                        .foregroundStyle(AppColor.secondaryText)
                        .frame(width: 44, height: 44, alignment: .topTrailing)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: 720)
        .padding(.horizontal, AppSpacing.screen)
        .padding(.top, AppSpacing.small)
        .task(id: job.id) {
            AccessibilityNotification.Announcement(String(localized: "Job created")).post()
        }
    }
}

private struct JobStatusFilter: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Binding var selection: JobStatus?

    var body: some View {
        if dynamicTypeSize >= .xxLarge {
            picker
                .pickerStyle(.menu)
                .frame(minHeight: 44)
        } else {
            picker
                .pickerStyle(.segmented)
                .controlSize(.large)
        }
    }

    private var picker: some View {
        Picker("Job status", selection: $selection) {
            Text("All").tag(nil as JobStatus?)
            ForEach(JobStatus.allCases) { status in
                Text(status.label).tag(Optional(status))
            }
        }
    }
}

private struct JobResults: View {
    let result: JobLibraryFilters.Result
    let onClear: () -> Void

    var body: some View {
        switch result {
        case .emptyLibrary:
            EmptyView()
        case .noMatches:
            AppCard {
                VStack(spacing: AppSpacing.regular) {
                    AppEmptyState(
                        title: "No matching jobs",
                        message: "Try another search or change your filters.",
                        symbol: "magnifyingglass"
                    )
                    Button("Clear filters", action: onClear)
                        .buttonStyle(SecondaryButtonStyle())
                }
            }
        case .jobs(let jobs):
            ForEach(jobs, id: \.id) { job in
                JobRowView(job: job)
                    .id(job.id)
            }
        }
    }
}

private struct EmptyJobsLibrary: View {
    let onAddJob: () -> Void

    var body: some View {
        GeometryReader { viewport in
            ScrollView {
                VStack(spacing: AppSpacing.section) {
                    Image(systemName: "folder.fill")
                        .font(.largeTitle.weight(.medium))
                        .foregroundStyle(AppColor.accent)
                        .padding(AppSpacing.screen)
                        .background(AppColor.surface, in: Circle())
                        .accessibilityHidden(true)

                    VStack(spacing: AppSpacing.small) {
                        Text("No jobs yet")
                            .font(AppType.section)
                            .foregroundStyle(AppColor.text)
                            .accessibilityAddTraits(.isHeader)
                        Text("Create your first job to start organising your work and showcasing your transformations.")
                            .font(AppType.body)
                            .foregroundStyle(AppColor.secondaryText)
                    }
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                    Button(action: onAddJob) {
                        Text("Create your first job")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                }
                .frame(maxWidth: 360)
                .padding(AppSpacing.section)
                .frame(maxWidth: .infinity, minHeight: viewport.size.height)
            }
        }
    }
}
