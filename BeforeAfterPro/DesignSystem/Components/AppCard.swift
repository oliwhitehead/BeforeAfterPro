import SwiftUI

struct AppCard<Content: View>: View {
    var borderColor: Color = AppColor.border
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(AppSpacing.card)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppColor.surface, in: RoundedRectangle(cornerRadius: AppRadius.card))
            .overlay {
                RoundedRectangle(cornerRadius: AppRadius.card)
                    .strokeBorder(borderColor)
                    .allowsHitTesting(false)
            }
    }
}
