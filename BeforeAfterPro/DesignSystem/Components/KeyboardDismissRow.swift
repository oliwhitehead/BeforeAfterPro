import SwiftUI

struct KeyboardDismissRow: View {
    let onDismiss: () -> Void

    var body: some View {
        HStack {
            Spacer()
            button
        }
        .padding(.horizontal, AppSpacing.screen)
        .padding(.top, AppSpacing.small)
        .padding(.bottom, AppSpacing.regular)
    }

    @ViewBuilder
    private var button: some View {
        let control = Button {
            onDismiss()
        } label: {
            Label("Hide keyboard", systemImage: "keyboard.chevron.compact.down")
                .labelStyle(.iconOnly)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Circle())
        }

        if #available(iOS 26, *) {
            control
                .buttonStyle(.glass)
                .buttonBorderShape(.circle)
        } else {
            control
                .buttonStyle(.plain)
                .foregroundStyle(AppColor.accent)
                .background(.thinMaterial, in: Circle())
                .overlay {
                    Circle().strokeBorder(AppColor.border).allowsHitTesting(false)
                }
        }
    }
}
