import SwiftUI

/// Floating feedback banner for save, update, delete, and error notifications.
struct ToastBannerView: View {
    let message: ToastMessage
    let onDismiss: () -> Void

    private var iconName: String {
        switch message.style {
        case .success: return "checkmark.circle.fill"
        case .info: return "info.circle.fill"
        case .error: return "exclamationmark.triangle.fill"
        }
    }

    private var tintColor: Color {
        switch message.style {
        case .success: return MonetaTheme.Colors.income
        case .info: return MonetaTheme.Colors.accent
        case .error: return MonetaTheme.Colors.danger
        }
    }

    var body: some View {
        HStack(spacing: MonetaTheme.Spacing.xs) {
            Image(systemName: iconName)
                .foregroundColor(tintColor)
                .font(.subheadline.weight(.semibold))

            Text(message.title)
                .font(MonetaTheme.Typography.callout.weight(.medium))
                .foregroundColor(MonetaTheme.Colors.textPrimary)

            Spacer(minLength: MonetaTheme.Spacing.xs)

            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(MonetaTheme.Colors.textSecondary)
            }
            .accessibilityLabel("Dismiss notification")
        }
        .padding(.horizontal, MonetaTheme.Spacing.md)
        .padding(.vertical, MonetaTheme.Spacing.sm)
        .background(MonetaTheme.Colors.surface)
        .clipShape(Capsule())
        .overlay(
            Capsule()
                .strokeBorder(MonetaTheme.Colors.border, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 6)
        .padding(.horizontal, MonetaTheme.Spacing.md)
    }
}

/// Reusable empty state card with icon, title, subtitle, and optional action button.
struct EmptyStateCard: View {
    let systemImage: String
    let title: String
    let subtitle: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: MonetaTheme.Spacing.sm) {
            Image(systemName: systemImage)
                .font(.system(size: 32, weight: .medium))
                .foregroundColor(MonetaTheme.Colors.accent)
                .padding(MonetaTheme.Spacing.sm)
                .background(MonetaTheme.Colors.accent.opacity(0.12))
                .clipShape(Circle())

            Text(title)
                .font(MonetaTheme.Typography.sectionTitle)
                .foregroundColor(MonetaTheme.Colors.textPrimary)
                .multilineTextAlignment(.center)

            Text(subtitle)
                .font(MonetaTheme.Typography.callout)
                .foregroundColor(MonetaTheme.Colors.textSecondary)
                .multilineTextAlignment(.center)

            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .buttonStyle(.borderedProminent)
                    .tint(MonetaTheme.Colors.accent)
                    .padding(.top, MonetaTheme.Spacing.xxs)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, MonetaTheme.Spacing.xl)
        .padding(.horizontal, MonetaTheme.Spacing.md)
        .monetaCard()
    }
}
