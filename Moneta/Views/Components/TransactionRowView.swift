import SwiftUI

/// Reusable transaction row displaying category icon, title, account/date, and formatted amount.
struct TransactionRowView: View {
    let transaction: Transaction
    let accountName: String?
    let currency: CurrencyCode

    private var formattedAmount: String {
        CurrencyFormatterService.format(
            transaction.signedAmount,
            currency: currency,
            showSign: true
        )
    }

    private var amountColor: Color {
        transaction.type == .income ? MonetaTheme.Colors.income : MonetaTheme.Colors.textPrimary
    }

    var body: some View {
        HStack(spacing: MonetaTheme.Spacing.sm) {
            CategoryBadgeView(category: transaction.category)

            VStack(alignment: .leading, spacing: 3) {
                Text(transaction.title)
                    .font(MonetaTheme.Typography.cardTitle)
                    .foregroundColor(MonetaTheme.Colors.textPrimary)
                    .lineLimit(1)

                HStack(spacing: 6) {
                    Text(transaction.category.displayName)
                    if let accountName {
                        Text("•")
                        Text(accountName)
                    }
                }
                .font(MonetaTheme.Typography.caption)
                .foregroundColor(MonetaTheme.Colors.textSecondary)
                .lineLimit(1)
            }

            Spacer(minLength: MonetaTheme.Spacing.xs)

            VStack(alignment: .trailing, spacing: 3) {
                Text(formattedAmount)
                    .font(MonetaTheme.Typography.cardTitle.monospacedDigit())
                    .foregroundColor(amountColor)

                Text(transaction.date, format: .dateTime.month(.abbreviated).day())
                    .font(MonetaTheme.Typography.caption)
                    .foregroundColor(MonetaTheme.Colors.textSecondary)
            }
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(transaction.title), \(transaction.category.displayName)")
        .accessibilityValue(formattedAmount)
    }
}
