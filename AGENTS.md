# Before & After Pro — Project Instructions

## Project overview

Before & After Pro is a premium native iOS application designed for service-based businesses to capture, organise and compare before-and-after photographs, apply business branding and generate professional social media content and customer reports.

The initial target audience is mobile car detailers and valeting businesses, but the application must remain suitable for other industries.

## Technical stack

- Swift
- SwiftUI
- SwiftData
- Minimum deployment target: iOS 17.0
- Lightweight MVVM architecture
- Native Apple frameworks
- Local-first data storage
- No external backend
- No mandatory user accounts
- No unnecessary third-party dependencies

## Development principles

1. Implement features incrementally.
2. Review existing project files before making changes.
3. Preserve existing working functionality.
4. Avoid unnecessary refactoring.
5. Keep code modular, readable and maintainable.
6. Organise files by feature and responsibility.
7. Use reusable components instead of duplicating code.
8. Avoid placing unrelated functionality in ContentView.swift.
9. Handle errors and edge cases appropriately.
10. Use mock data only for previews and testing.
11. Support light and dark mode.
12. Support accessibility and Dynamic Type.
13. Do not introduce additional features unless explicitly requested.
14. Do not change the deployment target without approval.
15. Do not claim a successful build or test unless it has actually been performed.
16. Explain significant architectural decisions before implementing them.
17. Never delete existing functionality or user data without approval.

## Design direction

The application should feel premium, modern, professional and intuitive.

Use Apple SF Pro typography and SF Symbols.

### Colour palette

- Obsidian: #101318
- Graphite: #1C222C
- Electric blue: #3978F6
- Off-white: #F5F7FA
- Slate: #8E99A9
- Success green: #27C58A

Use semantic colour definitions that adapt to light and dark mode.

### Interface principles

- Generous spacing.
- Large photographic previews.
- Clear visual hierarchy.
- Rounded cards.
- Native iOS navigation.
- Consistent button styles.
- Subtle animations.
- Minimal unnecessary decoration.
- Accessible touch targets and colour contrast.

## Primary navigation

The application contains four main tabs:

- Home
- Jobs
- Templates
- Settings

## Core product features

- Job creation and management.
- Before-and-after photo pairs.
- Persistent local storage.
- Professional comparison templates.
- Business branding.
- Image exporting.
- PDF customer reports.
- Native sharing.
- MatchShot guided camera.
- Interactive comparison slider.
- One-time Pro purchase.

## Development workflow

For every development task:

1. Review the relevant existing files.
2. Explain the proposed implementation briefly.
3. Identify the files that will be created or modified.
4. Implement only the requested milestone.
5. Check for compatibility with existing functionality.
6. Build and test where the environment permits.
7. Report any errors, limitations or incomplete functionality.
8. Provide clear manual testing instructions.
9. After completing each development task, update the repository-root `DEVELOPMENT_LOG.md` before handing off. Append a dated entry and refresh the current status as needed. Record scope, affected files, build and test results actually obtained, checkpoints, limitations and the next step. Preserve earlier entries, distinguish unverified information from verified results and exclude credentials, personal information and customer data. Keep the log outside the application target.

The full product specification should be consulted whenever a requirement is unclear.

Prioritise stability, simplicity and quality over adding unnecessary functionality.
