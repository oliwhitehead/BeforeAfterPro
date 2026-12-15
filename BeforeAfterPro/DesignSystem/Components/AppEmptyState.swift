import SwiftUI

struct AppEmptyState: View {
    let title: LocalizedStringKey
    let message: LocalizedStringKey
    let symbol: String

    var body: some View {
        VStack(spacing: AppSpacing.small) {
            Image(systemName: symbol)
                .font(.title2)
                .foregroundStyle(AppColor.accent)
                .padding(AppSpacing.regular)
                .background(AppColor.canvas, in: Circle())
                .accessibilityHidden(true)

            Text(title)
                .font(AppType.headline)
                .foregroundStyle(AppColor.text)

            Text(message)
                .font(AppType.detail)
                .foregroundStyle(AppColor.secondaryText)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppSpacing.regular)
        .accessibilityElement(children: .combine)
    }
}
