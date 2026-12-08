import SwiftUI

/// Rounded-square category icon badge.
struct CategoryBadgeView: View {
    let category: TransactionCategory
    var size: CGFloat = 40

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                .fill(category.tintColor.opacity(0.14))

            Image(systemName: category.systemImage)
                .font(.system(size: size * 0.42, weight: .semibold))
                .foregroundColor(category.tintColor)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// Workspace indicator pill showing whether Demo Portfolio or Personal Ledger is active.
struct WorkspaceModePill: View {
    let mode: DataMode

    var body: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(mode == .demo ? MonetaTheme.Colors.warning : MonetaTheme.Colors.income)
                .frame(width: 7, height: 7)

            Text(mode == .demo ? "Demo" : "Personal")
                .font(MonetaTheme.Typography.micro)
                .foregroundColor(MonetaTheme.Colors.textSecondary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(MonetaTheme.Colors.surfaceSecondary)
        .clipShape(Capsule())
        .fixedSize()
        .accessibilityLabel("Active workspace: \(mode.title)")
    }
}
