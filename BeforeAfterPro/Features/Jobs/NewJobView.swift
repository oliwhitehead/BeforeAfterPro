import SwiftData
import SwiftUI
import UIKit

struct NewJobView: View {
    private enum Field: Hashable { case title, service, customer, notes }

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @FocusState private var focusedField: Field?
    @State private var draft: JobDraft
    @State private var showsDiscardConfirmation = false
    @State private var showsDatePicker = false
    @State private var isKeyboardVisible = false
    @State private var opensDateAfterKeyboardHides = false
    @State private var submission = NewJobSubmission()
    @State private var isSaving = false
    @State private var showsSaveError = false

    @State private var original: JobDraft
    private let onSaved: (CreatedJob) -> Void
    private var hasChanges: Bool { draft != original }

    init(initialDraft: JobDraft = JobDraft(), onSaved: @escaping (CreatedJob) -> Void) {
        _original = State(initialValue: initialDraft)
        _draft = State(initialValue: initialDraft)
        self.onSaved = onSaved
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { scroll in
                Form {
                    Section("Job details") {
                        VStack(alignment: .leading, spacing: AppSpacing.small) {
                            Text("Job title *")
                                .font(AppType.headline)
                                .accessibilityHidden(true)
                            TextField("Job title", text: $draft.title, prompt: Text("e.g. BMW 3 Series"))
                                .accessibilityLabel("Job title, required")
                                .textInputAutocapitalization(.words)
                                .submitLabel(.next)
                                .focused($focusedField, equals: .title)
                                .onSubmit { focusedField = .service }
                            titleFeedback
                        }
                        .accessibilityElement(children: .contain)

                        VStack(alignment: .leading, spacing: AppSpacing.small) {
                            Text("Service").font(AppType.headline)
                            TextField("Service", text: $draft.service, prompt: Text("e.g. Full valet"))
                                .textInputAutocapitalization(.sentences)
                                .submitLabel(.next)
                                .focused($focusedField, equals: .service)
                                .onSubmit { focusedField = .customer }
                        }
                        .accessibilityElement(children: .contain)

                        jobDateControl
                    }

                    Section("Customer") {
                        VStack(alignment: .leading, spacing: AppSpacing.small) {
                            Text("Customer name").font(AppType.headline)
                            TextField("Customer name", text: $draft.customerName, prompt: Text("Enter customer name"))
                                .textInputAutocapitalization(.words)
                                .textContentType(.name)
                                .submitLabel(.next)
                                .focused($focusedField, equals: .customer)
                                .onSubmit { focusedField = .notes }
                        }
                        .accessibilityElement(children: .contain)
                        .id(Field.customer)
                    }

                    Section("Additional information") {
                        VStack(alignment: .leading, spacing: AppSpacing.small) {
                            Text("Notes").font(AppType.headline)
                            TextField(
                                "Notes", text: $draft.notes,
                                prompt: Text("Add any additional job information..."), axis: .vertical
                            )
                            .lineLimit(4...8)
                            .textInputAutocapitalization(.sentences)
                            .focused($focusedField, equals: .notes)

                            if draft.notesCount >= JobDraft.notesCounterThreshold {
                                Text("\(draft.notesCount) / \(JobDraft.notesLimit) characters")
                                    .font(AppType.detail.monospacedDigit())
                                    .foregroundStyle(AppColor.secondaryText)
                            }
                            if draft.areNotesTooLong {
                                JobFieldFeedback(message: "Notes must be 1,000 characters or fewer.")
                            }
                        }
                        .accessibilityElement(children: .contain)
                        .id(Field.notes)
                    }
                }
                .disabled(isSaving)
                .background {
                    if focusedField != nil {
                        FormBackgroundTap { focusedField = nil }
                    }
                }
                .onChange(of: focusedField) { _, _ in revealFocusedField(using: scroll) }
                .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardDidShowNotification)) { _ in
                    revealFocusedField(using: scroll)
                }
                .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
                    isKeyboardVisible = true
                }
                .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardDidHideNotification)) { _ in
                    isKeyboardVisible = false
                    if opensDateAfterKeyboardHides {
                        opensDateAfterKeyboardHides = false
                        showsDatePicker = true
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollContentBackground(.hidden)
            .background(AppColor.canvas)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if focusedField != nil {
                    KeyboardDismissRow { focusedField = nil }
                }
            }
            .navigationTitle("New Job")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: cancel)
                        .disabled(isSaving)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(!draft.isValid || isSaving)
                }
            }
            .alert("Discard changes?", isPresented: $showsDiscardConfirmation) {
                Button("Discard Changes", role: .destructive) { dismiss() }
                Button("Keep Editing", role: .cancel) {}
            } message: {
                Text("The information you've entered will be lost.")
            }
            .alert("Unable to save job", isPresented: $showsSaveError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Your job couldn’t be saved. Your information is still available. Please try again.")
            }
        }
        .tint(AppColor.accent)
        .interactiveDismissDisabled(hasChanges || isSaving)
    }

    private var jobDateControl: some View {
        HStack {
            Text("Job date")
                .accessibilityHidden(true)
            Spacer()
            Button {
                if isKeyboardVisible {
                    opensDateAfterKeyboardHides = true
                } else {
                    showsDatePicker = true
                }
                focusedField = nil
            } label: {
                Text(draft.jobDate, format: .dateTime.day().month(.abbreviated).year())
                    .padding(.horizontal, AppSpacing.regular)
                    .padding(.vertical, AppSpacing.small)
                    .background(AppColor.canvas, in: Capsule())
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Job date")
            .accessibilityValue(draft.jobDate.formatted(date: .abbreviated, time: .omitted))
            .popover(isPresented: $showsDatePicker, arrowEdge: .top) {
                DatePicker("Job date", selection: $draft.jobDate, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .padding(AppSpacing.regular)
                    .frame(idealWidth: 320)
                    .fixedSize(horizontal: true, vertical: false)
                    .onChange(of: draft.jobDate) { _, _ in showsDatePicker = false }
                    .presentationCompactAdaptation(.popover)
            }
        }
    }

    @ViewBuilder
    private var titleFeedback: some View {
        switch draft.titleIssue {
        case .tooLong:
            JobFieldFeedback(message: "Job title must be 80 characters or fewer.")
        case .required where !draft.title.isEmpty:
            JobFieldFeedback(message: "Enter a job title.")
        default:
            EmptyView()
        }
    }

    private func revealFocusedField(using scroll: ScrollViewProxy) {
        guard let field = focusedField, field == .customer || field == .notes else { return }
        withAnimation { scroll.scrollTo(field, anchor: .center) }
    }

    private func cancel() {
        guard !isSaving else { return }
        opensDateAfterKeyboardHides = false
        if hasChanges {
            focusedField = nil
            showsDiscardConfirmation = true
        } else {
            dismiss()
        }
    }

    private func save() {
        guard draft.isValid, !isSaving else { return }
        isSaving = true
        opensDateAfterKeyboardHides = false
        focusedField = nil

        do {
            let createdJob = try submission.save(draft, in: modelContext.container)
            onSaved(createdJob)
            dismiss()
        } catch {
            isSaving = false
            showsSaveError = true
        }
    }
}

private struct JobFieldFeedback: View {
    let message: LocalizedStringKey

    var body: some View {
        Label {
            Text(message)
        } icon: {
            Image(systemName: "exclamationmark.circle")
                .accessibilityHidden(true)
        }
        .font(AppType.detail)
        .foregroundStyle(AppColor.inProgress)
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Observes form taps without intercepting the native controls or scroll gestures.
private struct FormBackgroundTap: UIViewRepresentable {
    let onTap: () -> Void

    func makeUIView(context: Context) -> TapRegion {
        let region = TapRegion()
        region.isUserInteractionEnabled = false
        region.onTap = onTap
        return region
    }

    func updateUIView(_ region: TapRegion, context: Context) {
        region.onTap = onTap
    }

    final class TapRegion: UIView, UIGestureRecognizerDelegate {
        var onTap: (() -> Void)?

        private lazy var recognizer: UITapGestureRecognizer = {
            let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap))
            tap.cancelsTouchesInView = false
            tap.delegate = self
            return tap
        }()

        override func didMoveToWindow() {
            super.didMoveToWindow()
            recognizer.view?.removeGestureRecognizer(recognizer)
            window?.addGestureRecognizer(recognizer)
        }

        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
            guard bounds.contains(touch.location(in: self)) else { return false }
            var view = touch.view
            while let candidate = view {
                if candidate is any UITextInput || candidate is UIControl { return false }
                view = candidate.superview
            }
            return true
        }

        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
        ) -> Bool {
            true
        }

        @objc private func handleTap() {
            onTap?()
        }
    }
}
