import SwiftUI

struct TemplatesView: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var columns: [GridItem] {
        [GridItem(.adaptive(minimum: dynamicTypeSize.isAccessibilitySize ? 280 : 148),
                  spacing: AppSpacing.regular, alignment: .top)]
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.section) {
                Text("Explore layout concepts for sharing before-and-after photos.")
                    .font(AppType.body)
                    .foregroundStyle(AppColor.secondaryText)

                LazyVGrid(columns: columns, spacing: AppSpacing.regular) {
                    ForEach(TemplateConcept.catalogue) { concept in
                        TemplateConceptCard(concept: concept)
                    }
                }
            }
            .frame(maxWidth: 720)
            .padding(AppSpacing.screen)
            .frame(maxWidth: .infinity)
        }
        .background(AppColor.canvas.ignoresSafeArea())
        .navigationTitle("Templates")
    }
}

private struct TemplateConcept: Identifiable {
    let title: LocalizedStringKey
    let symbol: String
    let isPro: Bool

    var id: String { symbol }

    static let catalogue = [
        Self(title: "Side by Side", symbol: "rectangle.split.2x1", isPro: false),
        Self(title: "Top and Bottom", symbol: "rectangle.split.1x2", isPro: false),
        Self(title: "Photo Collage", symbol: "rectangle.split.2x2", isPro: true),
        Self(title: "Branded Feature", symbol: "photo.badge.plus", isPro: true)
    ]
}

private struct TemplateConceptCard: View {
    let concept: TemplateConcept

    var body: some View {
        AppCard {
            VStack(alignment: .leading, spacing: AppSpacing.small) {
                Image(systemName: concept.symbol)
                    .font(.largeTitle)
                    .foregroundStyle(AppColor.accent)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 88)
                    .background(AppColor.canvas, in: RoundedRectangle(cornerRadius: AppRadius.control))
                    .accessibilityHidden(true)

                Text(concept.title)
                    .font(AppType.headline)
                    .foregroundStyle(AppColor.text)

                Text(concept.isPro ? "Pro" : "Free")
                    .font(AppType.badge)
                    .foregroundStyle(concept.isPro ? AppColor.accent : AppColor.secondaryText)
                    .padding(.horizontal, AppSpacing.small)
                    .padding(.vertical, 4)
                    .background(AppColor.canvas, in: Capsule())
            }
        }
        .accessibilityElement(children: .combine)
    }
}
