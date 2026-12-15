import SwiftUI

struct SettingsView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.section) {
                ProUpgradeCard()

                AppCard {
                    VStack(alignment: .leading, spacing: AppSpacing.regular) {
                        SettingsRow(title: "Business Profile", symbol: "building.2")
                        Divider()
                        SettingsRow(title: "Appearance", symbol: "circle.lefthalf.filled")
                        Divider()
                        SettingsRow(title: "Export Preferences", symbol: "square.and.arrow.up")
                        Divider()
                        SettingsRow(title: "Privacy", symbol: "lock.shield")
                        Divider()
                        SettingsRow(title: "About", symbol: "info.circle")
                    }
                }
            }
            .frame(maxWidth: 720)
            .padding(AppSpacing.screen)
            .frame(maxWidth: .infinity)
        }
        .background(AppColor.canvas.ignoresSafeArea())
        .navigationTitle("Settings")
    }
}

private struct ProUpgradeCard: View {
    @State private var showsProNotice = false

    var body: some View {
        AppCard {
            VStack(alignment: .leading, spacing: AppSpacing.regular) {
                Label("Before & After Pro", systemImage: "sparkles")
                    .font(AppType.section)
                    .foregroundStyle(AppColor.text)
                    .accessibilityAddTraits(.isHeader)

                Text("Pro will include premium templates, business branding and customer reports.")
                    .font(AppType.body)
                    .foregroundStyle(AppColor.secondaryText)

                Button("Upgrade to Pro") {
                    showsProNotice = true
                }
                .buttonStyle(SecondaryButtonStyle())
            }
        }
        .alert("Pro is coming", isPresented: $showsProNotice) {
            Button("OK", role: .cancel) {}
        }
    }
}

private struct SettingsRow: View {
    let title: LocalizedStringKey
    let symbol: String

    var body: some View {
        HStack(spacing: AppSpacing.regular) {
            Image(systemName: symbol)
                .foregroundStyle(AppColor.accent)
                .frame(minWidth: 26)
                .accessibilityHidden(true)

            Text(title)
                .font(AppType.headline)
                .foregroundStyle(AppColor.text)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(minHeight: 44)
    }
}
