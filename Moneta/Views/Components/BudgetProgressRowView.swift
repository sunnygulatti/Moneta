import SwiftUI

/// Reusable monthly budget progress row with semantic status coloring and remaining indicator.
struct BudgetProgressRowView: View {
    let progress: BudgetProgress
    let currency: CurrencyCode

    private var barColor: Color {
        switch progress.status {
        case .onTrack: return MonetaTheme.Colors.accent
        case .approachingLimit: return MonetaTheme.Colors.warning
        case .overBudget: return MonetaTheme.Colors.danger
        }
    }

    private var remainingText: String {
        if progress.isOverBudget {
            let over = CurrencyFormatterService.format(progress.overAmount, currency: currency)
            return "\(over) over budget"
        } else {
            let left = CurrencyFormatterService.format(progress.remaining, currency: currency)
            return "\(left) left"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: MonetaTheme.Spacing.xs) {
            HStack(spacing: MonetaTheme.Spacing.sm) {
                CategoryBadgeView(category: progress.budget.category, size: 34)

                VStack(alignment: .leading, spacing: 2) {
                    Text(progress.budget.category.displayName)
                        .font(MonetaTheme.Typography.cardTitle)
                        .foregroundColor(MonetaTheme.Colors.textPrimary)

                    Text("\(CurrencyFormatterService.format(progress.spent, currency: currency)) of \(CurrencyFormatterService.format(progress.limit, currency: currency))")
                        .font(MonetaTheme.Typography.caption.monospacedDigit())
                        .foregroundColor(MonetaTheme.Colors.textSecondary)
                }

                Spacer()

                Text(progress.status.label)
                    .font(MonetaTheme.Typography.micro)
                    .foregroundColor(barColor)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(barColor.opacity(0.12))
                    .clipShape(Capsule())
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(MonetaTheme.Colors.surfaceSecondary)
                        .frame(height: 8)

                    Capsule()
                        .fill(barColor)
                        .frame(
                            width: max(0, min(geometry.size.width, geometry.size.width * progress.clampedProgress)),
                            height: 8
                        )
                        .animation(.easeOut(duration: 0.35), value: progress.clampedProgress)
                }
            }
            .frame(height: 8)

            HStack {
                Text("\(Int((progress.utilizationRatio * 100).rounded()))% used")
                    .font(MonetaTheme.Typography.caption.monospacedDigit())
                    .foregroundColor(MonetaTheme.Colors.textSecondary)

                Spacer()

                Text(remainingText)
                    .font(MonetaTheme.Typography.caption.weight(.medium).monospacedDigit())
                    .foregroundColor(progress.isOverBudget ? MonetaTheme.Colors.danger : MonetaTheme.Colors.textSecondary)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(progress.budget.category.displayName) budget")
        .accessibilityValue("\(Int((progress.utilizationRatio * 100).rounded())) percent used, \(remainingText)")
    }
}
