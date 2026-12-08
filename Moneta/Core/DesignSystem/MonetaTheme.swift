import SwiftUI

/// Centralized design system tokens for Moneta.
/// Provides semantic colors, typography hierarchy, spacing, corner radii, and card styling
/// with full Light/Dark mode and Dynamic Type support.
enum MonetaTheme {

    // MARK: - Colors

    enum Colors {
        static let background = Color(
            UIColor { traits in
                traits.userInterfaceStyle == .dark
                    ? UIColor(red: 0.059, green: 0.067, blue: 0.082, alpha: 1) // #0F1115
                    : UIColor(red: 0.969, green: 0.969, blue: 0.961, alpha: 1) // #F7F7F5
            }
        )

        static let surface = Color(
            UIColor { traits in
                traits.userInterfaceStyle == .dark
                    ? UIColor(red: 0.094, green: 0.106, blue: 0.129, alpha: 1) // #181B21
                    : UIColor(red: 1.000, green: 1.000, blue: 1.000, alpha: 1) // #FFFFFF
            }
        )

        static let surfaceSecondary = Color(
            UIColor { traits in
                traits.userInterfaceStyle == .dark
                    ? UIColor(red: 0.133, green: 0.149, blue: 0.180, alpha: 1) // #22262E
                    : UIColor(red: 0.941, green: 0.941, blue: 0.929, alpha: 1) // #F0F0ED
            }
        )

        static let border = Color(
            UIColor { traits in
                traits.userInterfaceStyle == .dark
                    ? UIColor(red: 0.165, green: 0.184, blue: 0.224, alpha: 1) // #2A2F39
                    : UIColor(red: 0.910, green: 0.910, blue: 0.894, alpha: 1) // #E8E8E4
            }
        )

        static let textPrimary = Color(
            UIColor { traits in
                traits.userInterfaceStyle == .dark
                    ? UIColor(red: 0.953, green: 0.957, blue: 0.965, alpha: 1)
                    : UIColor(red: 0.094, green: 0.106, blue: 0.125, alpha: 1)
            }
        )

        static let textSecondary = Color(
            UIColor { traits in
                traits.userInterfaceStyle == .dark
                    ? UIColor(red: 0.620, green: 0.647, blue: 0.698, alpha: 1)
                    : UIColor(red: 0.420, green: 0.447, blue: 0.486, alpha: 1)
            }
        )

        static let accent = Color("AccentColor")

        static let income = Color(
            UIColor { traits in
                traits.userInterfaceStyle == .dark
                    ? UIColor(red: 0.204, green: 0.780, blue: 0.553, alpha: 1)
                    : UIColor(red: 0.106, green: 0.498, blue: 0.353, alpha: 1)
            }
        )

        static let expense = Color(
            UIColor { traits in
                traits.userInterfaceStyle == .dark
                    ? UIColor(red: 0.941, green: 0.416, blue: 0.322, alpha: 1)
                    : UIColor(red: 0.784, green: 0.294, blue: 0.192, alpha: 1)
            }
        )

        static let warning = Color(
            UIColor { traits in
                traits.userInterfaceStyle == .dark
                    ? UIColor(red: 0.949, green: 0.663, blue: 0.231, alpha: 1)
                    : UIColor(red: 0.780, green: 0.490, blue: 0.102, alpha: 1)
            }
        )

        static let danger = Color(
            UIColor { traits in
                traits.userInterfaceStyle == .dark
                    ? UIColor(red: 1.000, green: 0.388, blue: 0.345, alpha: 1)
                    : UIColor(red: 0.725, green: 0.220, blue: 0.173, alpha: 1)
            }
        )
    }

    // MARK: - Spacing

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 20
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 32
    }

    // MARK: - Corner Radii

    enum Radius {
        static let sm: CGFloat = 10
        static let md: CGFloat = 16
        static let lg: CGFloat = 22
    }

    // MARK: - Typography

    enum Typography {
        static let heroAmount: Font = .system(.largeTitle, design: .rounded).weight(.bold)
        static let pageTitle: Font = .system(.title2, design: .default).weight(.bold)
        static let sectionTitle: Font = .system(.headline, design: .default).weight(.semibold)
        static let cardTitle: Font = .system(.subheadline, design: .default).weight(.semibold)
        static let body: Font = .system(.body, design: .default)
        static let callout: Font = .system(.callout, design: .default)
        static let caption: Font = .system(.caption, design: .default)
        static let micro: Font = .system(.caption2, design: .default).weight(.medium)
    }
}

/// Reusable card container modifier applying Moneta's surface, hairline border, and subtle shadow.
struct MonetaCardModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    var padding: CGFloat = MonetaTheme.Spacing.md
    var cornerRadius: CGFloat = MonetaTheme.Radius.md

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(MonetaTheme.Colors.surface)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(MonetaTheme.Colors.border, lineWidth: 1)
            )
            .shadow(
                color: colorScheme == .light ? Color.black.opacity(0.035) : Color.clear,
                radius: 10,
                x: 0,
                y: 4
            )
    }
}

extension View {
    func monetaCard(
        padding: CGFloat = MonetaTheme.Spacing.md,
        cornerRadius: CGFloat = MonetaTheme.Radius.md
    ) -> some View {
        modifier(MonetaCardModifier(padding: padding, cornerRadius: cornerRadius))
    }
}
