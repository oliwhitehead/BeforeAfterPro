# Before & After Pro development log

## Current status — 2026-12-22

- **Milestone 1 is complete.** Milestone 2 is implemented through Step 6, functional job saving.
- **Latest task:** Verified the functional job management recovery checkpoint (Step 6A).
- **New Job** opens from Home, the Jobs toolbar and the empty Jobs Library. Valid drafts save locally and receive a reference. Cancelled and failed submissions leave the store unchanged.
- **Git baseline:** Step 6A packages Steps 4–6 and their refinements on top of `f9efc21`. The checkpoint identifier can be recorded in the next log update.
- **Recommended next step:** Step 7, the Home dashboard improvements.

## Architecture

- Native SwiftUI with four tab-specific navigation stacks and an iOS 17.0 deployment target. Git tracks `BeforeAfterPro.xcodeproj/project.xcproj`.
- `ModelStore` injects one persistent local SwiftData container. CloudKit is disabled. The schema includes `Job`, `PhotoPair`, `BusinessProfile`, legacy `Item` and `JobReferenceCounter`. Jobs own photo pairs through an inverse relationship with cascade deletion.
- Additive model changes keep earlier records readable. Missing job dates and update dates fall back to the original creation date. Missing notes read as empty text, and historical completion dates are left unset. Frozen schema fixtures exercise older stores in temporary locations.
- `JobReferenceService` serialises allocation on the main actor and saves the job and persistent counter in one dedicated context. Startup preparation preserves valid references, fills missing ones deterministically and stops on conflicts. Deleting jobs does not reset the counter.
- Jobs reads live records through `@Query`. It filters titles and status, sorts in memory by job date, creation date and UUID, and uses read-only cards. Fictional preview data uses isolated in-memory storage.

## Dated history

Dates below are from Git or the build and test records in the project conversation. The results report what ran at each checkpoint. They are not claims of a fresh run for this documentation task.

### 2026-12-11 to 2026-12-15 — Milestone 1, application foundation

- Initial Xcode setup, modular folder structure, semantic design system, Home, Jobs, Templates and Settings, plus local SwiftData and in-memory previews. Job creation and Pro actions were placeholders.
- Main files included `App/BeforeAfterProApp.swift`, `App/RootTabView.swift`, feature views, `DesignSystem`, `Models/{Job,PhotoPair,BusinessProfile}.swift`, `Services/ModelStore.swift` and `Resources/Assets.xcassets`.
- On December 14, the app built and the four tabs and placeholder actions were smoke-tested on an iPhone simulator. On December 15, the SwiftData audit verified **8/8** tests on iPhone 17 with iOS 27.2, including record lifecycle, inverse and cascade behavior, and reopening disk storage. See [SwiftData_Verification_Report.md](SwiftData_Verification_Report.md).
- Checkpoint `c434657` records the foundation. The audit added `SwiftDataPersistenceTests.swift` and an explicit test-store URL overload in `ModelStore.swift`.

### 2026-12-16 — Milestone 2, Step 1 verification and foundation checkpoint

- Step 1 traced the creation callbacks and reviewed the schema, tests and Git changes. Step 1C verified the moved asset catalogue and the working copy. The app built and **8/8** tests passed on iPhone 17 with iOS 27.2. Two unsupported CloudKit equality assertions were removed while the production setting remained explicit.
- Step 1D produced local checkpoint `c13c2a3`. The same tree is recorded in the current branch history as `e330054`. It contains the platform settings, preview import, test correction, old catalogue duplicate deletions and verification docs. The isolated export built, but its tests could not launch because Xcode lacked pseudo-terminal permission.
- Follow-up `89bac6c` records the separate primary-button styling change and tracked Xcode breakpoint metadata.

### 2026-12-18 — Milestone 2, Steps 2 and 3, database foundation

- **Step 2:** Added optional reference, customer and service fields, job date, notes, update date and optional completion date. `JobModelExpansionTests.swift` and `MilestoneOneSchema.swift` cover defaults, round trips and migration. The app built, and **12/12** tests passed on iPhone 17 with iOS 27.2.
- **Step 3:** Added persistent `JOB-0001` numbering, collision checks, rollback and startup preparation. Changes were in `JobReferenceCounter.swift`, `JobReferenceService.swift`, `ModelStore.swift` and `BeforeAfterProApp.swift`, with `StepTwoSchema.swift` and `JobReferenceServiceTests.swift` for verification. The app and test targets built, and **20/20** tests passed on iPhone 17 with iOS 27.2, including migrations from Milestone 1 and Step 2.
- **Step 3A:** Checkpoint `f9efc21` includes all nine Step 2 and 3 files. Its isolated export built. The test target also built, but pseudo-terminal permission prevented test execution from the export. The 20 passes apply to the working copy.

### 2026-12-18 — Milestone 2, Steps 4 and 4A, Jobs Library

- **Step 4:** Refined the live Jobs Library with stable date ordering, reusable cards and status badges, distinct empty and error states, and filter clearing. Added `JobLibraryFilters.swift`, `JobRowView.swift`, `JobStatusBadge.swift`, `JobsLibraryPreviews.swift` and `JobLibraryTests.swift`. Updated `JobsView.swift` and `AppTheme.swift`.
- **Step 4A:** Refined empty-state and card hierarchy, moved native search above filters, and added segmented status controls with a menu at larger text sizes. Also updated `AppCard.swift` and `RootTabView.swift` for scoped styling and preview tab selection.
- The app and test targets built at both steps. **24/24** selected tests passed on iOS 27.2 simulators in both runs. Four previews rendered for Step 4, and eight for Step 4A, including the actual tab container, dark appearance and larger text.

### 2026-12-21 — Milestone 2, Step 5, New Job form

- Replaced the shared creation alert with a native sheet. Added `JobDraft.swift`, `NewJobView.swift`, `NewJobPreviews.swift` and `JobDraftTests.swift`. Updated `RootTabView.swift`. The form uses a value draft, normalises inputs, gives inline validation and protects unsaved edits.
- The app and test targets built and eight previews rendered. The initial test run was cancelled. A retry passed **31/31** automated tests on iPhone Air with iOS 27.2. Simulator interaction confirmed all three entry points, disabled Save, returning to the originating tab, discard protection, draft reset and clean/dirty swipe behavior.
- Follow-up changes improved keyboard dismissal and focus scrolling, suppressed warnings on untouched blank fields, and added a floating circular keyboard control with a 12-point gap above predictive text. The control uses Liquid Glass on iOS 26 and later and a material fallback on earlier versions. Service is now optional free text with the placeholder **e.g. Full valet**. **Job title \*** is the only field the user must enter. The date defaults to today, and customer name, service and notes are optional.
- Builds succeeded after the follow-ups. The seven draft tests passed after the free-text Service change. The final label-only change was built successfully. The 31-test result predates those follow-ups.

### 2026-12-21 — Development handoff

- Added this log and updated `AGENTS.md` with the permanent handoff rule. This task changed repository-root documentation only. No new application build or test run was needed.

### 2026-12-21 — Step 5 keyboard dismissal

- Updated `NewJobView.swift` so a tap on non-input parts of the form dismisses the keyboard. Native controls and direct taps on editable fields retain their own touch handling. The app built successfully. On the iPhone Air simulator, tapping the section header dismissed the keyboard, and tapping Service directly from Job title moved focus while keeping the keyboard open. No automated tests were rerun and no Git checkpoint was created for this change.

### 2026-12-21 — Shared primary button styling

- Reused Home’s `PrimaryButtonStyle` for the Jobs empty-state action and Settings’ Pro action. Added adaptive fill and label colours in `AppTheme.swift`, with a slightly deeper blue in light mode for white text contrast and a lighter blue with dark text in dark mode. Updated `AppButtonStyles.swift`, `JobsView.swift` and `SettingsView.swift`. The app built, and the light and dark Jobs empty-state previews rendered and were visually checked. No automated tests were rerun.

### 2026-12-21 — New Job date picker keyboard handoff

- Updated `NewJobView.swift` so tapping Job date clears text focus and waits for a visible keyboard to finish closing before presenting the calendar. The app built successfully. On an iPhone 18 Pro simulator running iOS 27.2, the calendar opened after keyboard dismissal, selecting a different date updated the field, and the keyboard stayed hidden. No automated tests were rerun.

### 2026-12-22 — Milestone 2, Step 6, functional job saving

- Added `NewJobSubmission.swift` and `NewJobSubmissionTests.swift`. Updated `NewJobView.swift`, `NewJobPreviews.swift`, `RootTabView.swift` and `JobsView.swift`. The form validates and normalises the draft, preserves multiline notes and keeps one UUID per sheet across retries. The existing `JobReferenceService` commits the job and reference counter together. Failed saves retain the draft and offer a retry. There were no schema or reference service changes.
- On success, the sheet dismisses and Jobs is selected. The library clears search and status, then requests a scroll to the saved UUID once the live query sees it. A temporary confirmation uses the saved title and reference, with native success feedback.
- The app and test targets built successfully, and the app deployment target remains iOS 17.0. The existing App Intents metadata tooling warning appeared. The pre-edit iOS baseline returned no results. The updated CLI test runner could not launch because of pseudo-terminal permission, so no iOS test cases ran in that attempt. An isolated macOS harness running the same 31 existing tests and four Step 6 tests passed all 35, with zero failed or skipped.
- On a fresh iPhone Air simulator running iOS 27.2, verified Home and Jobs-toolbar saves, consecutive references, live Jobs updates, a backdated row in correct order, status reset, success feedback, a discarded third draft, and both jobs after process relaunch. The empty-library entry opened the form and was cancelled during the check. Resetting an active search on save, scrolling an off-screen new row, and completing a save from the empty entry were outside that interactive run.
- The Step 6 SwiftUI previews compiled. Rendering attempts timed out in Xcode. No Git checkpoint was created.

### 2026-12-22 — Shared job status badge on Home

- Updated `JobSummaryRow.swift` to reuse the Jobs Library’s `JobStatusBadge`. Both screens now use the same capsule, labels and adaptive colours. The app built successfully. No automated tests or device checks were run, and no checkpoint was created.

### 2026-12-22 — Service keyboard capitalisation

- Updated `NewJobView.swift` to use sentence capitalisation for Service. The app built successfully. No automated tests or device typing checks were run, and no checkpoint was created.

### 2026-12-22 — Dismissible job confirmation

- Updated `RootTabView.swift` and `JobsView.swift` so the Job created banner fades out after five seconds or when the user taps its top-right close button. Reduce Motion turns off the animation. The timeout and button share one dismissal path that checks the job ID, so an older timeout cannot dismiss a newer message. The app built successfully. Animation and tapping were not rechecked on a simulator or device.

### 2026-12-22 — Jobs search keyboard dismissal

- Extracted the existing floating keyboard control into `KeyboardDismissRow.swift` and reused it in `NewJobView.swift` and `JobsView.swift`. The Jobs control retracts the software keyboard while keeping the search active. The app built successfully. On the isolated iPhone Air simulator, tapping the button hid both the keyboard and the button while preserving the typed query and its matching job. No automated tests were rerun.

### 2026-12-22 — Milestone 2, Step 6A, functional job management checkpoint

- The project owner confirmed Step 6 passed manual testing. The checkpoint groups the Jobs Library and visual refinements, New Job and functional saving, shared status and button styling, keyboard and date-picker improvements, dismissible confirmation, previews, tests and development documentation.
- Xcode built the app and test targets and ran all **35 selected tests on iPhone Air with iOS 27.3**. All passed, with zero failures or skips. The prior Step 6 macOS result remains recorded separately. The exact proposed source also built for simulator testing from an isolated copy using the previously committed project settings. The app targets iOS 17.0. The build emitted the existing App Intents metadata tooling warning, with zero errors.
- The SwiftData schema, reference allocation, migration fixtures and dependencies match `f9efc21`. Xcode project upgrade settings and personal breakpoint edits are outside this checkpoint and remain in the working copy. Two personal Xcode metadata files are already tracked. A separate housekeeping change can add ignore rules and untrack personal files while retaining local copies.
- Step 6 is ready for Step 7. No Step 7 implementation or data reset was performed.

## Open issues and verification limits

- Steps after functional saving, including Home improvements, editing, job details, photos, exports and purchases, remain outside the implemented scope.
- The iOS 17.0 deployment target was verified. The recorded runtime migration and form checks used iOS 27.2 simulators. A full iOS 17, VoiceOver or final physical-device regression pass has not been verified.
- Isolated checkpoint exports built, but the embedded simulator tests could not launch due to pseudo-terminal permissions. The earlier working-copy test results are separately recorded above.
- The asset catalogue is configured and compiled. The app icon and accent assets were still placeholders at the Milestone 1 health check. Builds recorded an App Intents metadata tooling warning.
- A physical-device pause was confirmed as an Xcode breakpoint. Personal debugger settings are outside feature work and should be excluded from future feature checkpoints.
