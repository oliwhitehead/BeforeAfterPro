import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

enum AppColor {
    static let canvas = adaptive(light: 0xF5F7FA, dark: 0x101318)
    static let surface = adaptive(light: 0xFFFFFF, dark: 0x1C222C)
    static let text = adaptive(light: 0x101318, dark: 0xF5F7FA)
    static let secondaryText = adaptive(light: 0x4E596A, dark: 0x8E99A9)
    static let accent = adaptive(light: 0x245BC2, dark: 0x81A9FF)
    static let brand = rgb(0x3978F6)
    static let onBrand = rgb(0x101318)
    static let primaryButtonFill = adaptive(light: 0x326FE8, dark: 0x81A9FF)
    static let primaryButtonText = adaptive(light: 0xFFFFFF, dark: 0x101318)
    static let success = adaptive(light: 0x087551, dark: 0x27C58A)
    static let inProgress = adaptive(light: 0x824000, dark: 0xFFD18F)
    static let jobInProgressFill = adaptive(light: 0xFFF3E4, dark: 0x211A13)
    static let jobCompletedFill = adaptive(light: 0xEAF8F1, dark: 0x14221C)
    static let jobCompletedText = adaptive(light: 0x086A49, dark: 0x43D9A1)
    static let border = adaptive(light: 0xDCE2EC, dark: 0x374353)

    private static func adaptive(light: UInt32, dark: UInt32) -> Color {
        #if canImport(UIKit)
        Color(uiColor: UIColor { traits in
            UIColor(cgColor: components(traits.userInterfaceStyle == .dark ? dark : light))
        })
        #elseif canImport(AppKit)
        Color(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
            return NSColor(cgColor: components(isDark ? dark : light)) ?? .labelColor
        })
        #else
        rgb(light)
        #endif
    }

    private static func rgb(_ hex: UInt32) -> Color {
        let (red, green, blue) = channels(hex)
        return Color(red: red, green: green, blue: blue)
    }

    private static func components(_ hex: UInt32) -> CGColor {
        let (red, green, blue) = channels(hex)
        return CGColor(red: red, green: green, blue: blue, alpha: 1)
    }

    private static func channels(_ hex: UInt32) -> (Double, Double, Double) {
        (Double((hex >> 16) & 255) / 255, Double((hex >> 8) & 255) / 255,
         Double(hex & 255) / 255)
    }
}

enum AppType {
    static let hero: Font = .largeTitle.bold()
    static let section: Font = .title2.bold()
    static let headline: Font = .headline
    static let body: Font = .body
    static let detail: Font = .subheadline
    static let badge: Font = .caption.weight(.semibold)
}

enum AppSpacing {
    static let small: CGFloat = 8
    static let regular: CGFloat = 12
    static let card: CGFloat = 16
    static let screen: CGFloat = 20
    static let section: CGFloat = 24
}

enum AppRadius {
    static let control: CGFloat = 12
    static let card: CGFloat = 20
}
