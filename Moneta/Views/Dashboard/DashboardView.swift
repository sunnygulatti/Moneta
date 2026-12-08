import Charts
import SwiftUI

/// Primary overview screen displaying net balance, cash flow, accounts,
/// 7-day spending chart, budget health, and recent transactions.
struct DashboardView: View {
    @EnvironmentObject private var store: AppStore
    @StateObject private var viewModel = DashboardViewModel()

    @Binding var selectedTab: AppTab
    @State private var isPresentingAddTransaction = false
    @State private var editingTransaction: Transaction?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: MonetaTheme.Spacing.lg) {
                    if case .failed(let message) = store.loadState {
                        EmptyStateCard(
                            systemImage: "exclamationmark.triangle",
                            title: "Couldn't Load Ledger",
                            subtitle: message,
                            actionTitle: "Retry"
                        ) {
                            store.loadActiveWorkspace()
                        }
                    } else {
                        balanceHeroCard
                        accountsCarousel
                        spendingChartCard
                        budgetPreviewCard
                        recentTransactionsCard
                    }
                }
                .padding(.horizontal, MonetaTheme.Spacing.md)
                .padding(.vertical, MonetaTheme.Spacing.sm)
            }
            .background(MonetaTheme.Colors.background.ignoresSafeArea())
            .navigationTitle("Moneta")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    WorkspaceModePill(mode: store.dataMode)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        isPresentingAddTransaction = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundColor(MonetaTheme.Colors.accent)
                    }
                    .accessibilityLabel("Add transaction")
                }
            }
            .sheet(isPresented: $isPresentingAddTransaction) {
                TransactionFormView(
                    defaultAccountID: store.accounts.first?.id
                ) { transaction in
                    store.addTransaction(transaction)
                }
            }
            .sheet(item: $editingTransaction) { transaction in
                TransactionFormView(
                    transaction: transaction,
                    defaultAccountID: store.accounts.first?.id
                ) { updated in
                    store.updateTransaction(updated)
                }
            }
        }
    }

    // MARK: - Sections

    private var balanceHeroCard: some View {
        let total = viewModel.totalBalance(in: store)
        let income = viewModel.monthlyIncome(in: store)
        let expenses = viewModel.monthlyExpenses(in: store)

        return VStack(alignment: .leading, spacing: MonetaTheme.Spacing.md) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Total Net Balance")
                    .font(MonetaTheme.Typography.callout)
                    .foregroundColor(MonetaTheme.Colors.textSecondary)

                Text(CurrencyFormatterService.format(total, currency: store.currency))
                    .font(MonetaTheme.Typography.heroAmount.monospacedDigit())
                    .foregroundColor(MonetaTheme.Colors.textPrimary)
                    .minimumScaleFactor(0.75)
                    .lineLimit(1)
            }

            Divider()
                .overlay(MonetaTheme.Colors.border)

            HStack(spacing: MonetaTheme.Spacing.md) {
                cashFlowMetric(
                    title: "Monthly Income",
                    amount: income,
                    systemImage: "arrow.down.left",
                    tint: MonetaTheme.Colors.income
                )

                Divider()
                    .frame(height: 36)
                    .overlay(MonetaTheme.Colors.border)

                cashFlowMetric(
                    title: "Monthly Expenses",
                    amount: expenses,
                    systemImage: "arrow.up.right",
                    tint: MonetaTheme.Colors.expense
                )
            }
        }
        .monetaCard(padding: MonetaTheme.Spacing.lg, cornerRadius: MonetaTheme.Radius.lg)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Total net balance \(CurrencyFormatterService.format(total, currency: store.currency)), monthly income \(CurrencyFormatterService.format(income, currency: store.currency)), monthly expenses \(CurrencyFormatterService.format(expenses, currency: store.currency))")
    }

    private func cashFlowMetric(
        title: String,
        amount: Decimal,
        systemImage: String,
        tint: Color
    ) -> some View {
        HStack(spacing: MonetaTheme.Spacing.xs) {
            Image(systemName: systemImage)
                .font(.caption.weight(.bold))
                .foregroundColor(tint)
                .frame(width: 28, height: 28)
                .background(tint.opacity(0.12))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(MonetaTheme.Typography.caption)
                    .foregroundColor(MonetaTheme.Colors.textSecondary)

                Text(CurrencyFormatterService.format(amount, currency: store.currency))
                    .font(MonetaTheme.Typography.cardTitle.monospacedDigit())
                    .foregroundColor(MonetaTheme.Colors.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var accountsCarousel: some View {
        let summaries = viewModel.accountSummaries(in: store)

        return VStack(alignment: .leading, spacing: MonetaTheme.Spacing.sm) {
            Text("Accounts")
                .font(MonetaTheme.Typography.sectionTitle)
                .foregroundColor(MonetaTheme.Colors.textPrimary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: MonetaTheme.Spacing.sm) {
                    ForEach(summaries) { summary in
                        AccountCardView(summary: summary, currency: store.currency)
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }

    private var spendingChartCard: some View {
        let points = viewModel.weeklySpendingPoints(in: store)
        let weekTotal = points.reduce(Decimal.zero) { $0 + $1.total }

        return VStack(alignment: .leading, spacing: MonetaTheme.Spacing.sm) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("7-Day Spending")
                        .font(MonetaTheme.Typography.sectionTitle)
                        .foregroundColor(MonetaTheme.Colors.textPrimary)

                    Text("Total \(CurrencyFormatterService.format(weekTotal, currency: store.currency))")
                        .font(MonetaTheme.Typography.caption.monospacedDigit())
                        .foregroundColor(MonetaTheme.Colors.textSecondary)
                }

                Spacer()

                Button("Analytics") {
                    selectedTab = .analytics
                }
                .font(MonetaTheme.Typography.caption.weight(.semibold))
                .foregroundColor(MonetaTheme.Colors.accent)
            }

            if points.allSatisfy({ $0.total == 0 }) {
                Text("No expenses recorded in the past 7 days.")
                    .font(MonetaTheme.Typography.callout)
                    .foregroundColor(MonetaTheme.Colors.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, MonetaTheme.Spacing.xl)
            } else {
                Chart(points) { point in
                    BarMark(
                        x: .value("Day", point.label),
                        y: .value("Spent", NSDecimalNumber(decimal: point.total).doubleValue)
                    )
                    .foregroundStyle(MonetaTheme.Colors.accent)
                    .cornerRadius(6)
                }
                .chartYAxis {
                    AxisMarks(position: .leading) { value in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [3]))
                            .foregroundStyle(MonetaTheme.Colors.border)
                        AxisValueLabel {
                            if let doubleValue = value.as(Double.self) {
                                Text(CurrencyFormatterService.formatCompact(Decimal(doubleValue), currency: store.currency))
                                    .font(MonetaTheme.Typography.caption)
                            }
                        }
                    }
                }
                .chartXAxis {
                    AxisMarks { value in
                        AxisValueLabel()
                            .font(MonetaTheme.Typography.caption)
                    }
                }
                .frame(height: 170)
            }
        }
        .monetaCard()
    }

    private var budgetPreviewCard: some View {
        let budgets = viewModel.topBudgetProgress(in: store)

        return VStack(alignment: .leading, spacing: MonetaTheme.Spacing.md) {
            HStack {
                Text("Monthly Budgets")
                    .font(MonetaTheme.Typography.sectionTitle)
                    .foregroundColor(MonetaTheme.Colors.textPrimary)

                Spacer()

                Button("See All") {
                    selectedTab = .budgets
                }
                .font(MonetaTheme.Typography.caption.weight(.semibold))
                .foregroundColor(MonetaTheme.Colors.accent)
            }

            if budgets.isEmpty {
                Text("Set category budgets to track your monthly spending targets.")
                    .font(MonetaTheme.Typography.callout)
                    .foregroundColor(MonetaTheme.Colors.textSecondary)
                    .padding(.vertical, MonetaTheme.Spacing.xs)
            } else {
                VStack(spacing: MonetaTheme.Spacing.md) {
                    ForEach(budgets) { progress in
                        BudgetProgressRowView(progress: progress, currency: store.currency)
                    }
                }
            }
        }
        .monetaCard()
    }

    private var recentTransactionsCard: some View {
        let recent = viewModel.recentTransactions(in: store)

        return VStack(alignment: .leading, spacing: MonetaTheme.Spacing.sm) {
            HStack {
                Text("Recent Transactions")
                    .font(MonetaTheme.Typography.sectionTitle)
                    .foregroundColor(MonetaTheme.Colors.textPrimary)

                Spacer()

                Button("See All") {
                    selectedTab = .transactions
                }
                .font(MonetaTheme.Typography.caption.weight(.semibold))
                .foregroundColor(MonetaTheme.Colors.accent)
            }

            if recent.isEmpty {
                EmptyStateCard(
                    systemImage: "tray",
                    title: "No Transactions Yet",
                    subtitle: "Tap + to record your first income or expense.",
                    actionTitle: "Add Transaction"
                ) {
                    isPresentingAddTransaction = true
                }
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(recent.enumerated()), id: \.element.id) { index, transaction in
                        Button {
                            editingTransaction = transaction
                        } label: {
                            TransactionRowView(
                                transaction: transaction,
                                accountName: store.account(for: transaction.accountID)?.name,
                                currency: store.currency
                            )
                        }
                        .buttonStyle(.plain)

                        if index < recent.count - 1 {
                            Divider()
                                .overlay(MonetaTheme.Colors.border)
                        }
                    }
                }
            }
        }
        .monetaCard()
    }
}

/// Horizontal account card displaying institution, type, last four digits, and computed balance.
private struct AccountCardView: View {
    let summary: AccountSummary
    let currency: CurrencyCode

    var body: some View {
        VStack(alignment: .leading, spacing: MonetaTheme.Spacing.md) {
            HStack {
                Image(systemName: summary.account.type.systemImage)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(summary.account.type.accentColor)
                    .frame(width: 32, height: 32)
                    .background(summary.account.type.accentColor.opacity(0.14))
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

                Spacer()

                Text("•••• \(summary.account.lastFourDigits)")
                    .font(MonetaTheme.Typography.caption.monospacedDigit())
                    .foregroundColor(MonetaTheme.Colors.textSecondary)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(summary.account.name)
                    .font(MonetaTheme.Typography.cardTitle)
                    .foregroundColor(MonetaTheme.Colors.textPrimary)
                    .lineLimit(1)

                Text(summary.account.institution)
                    .font(MonetaTheme.Typography.caption)
                    .foregroundColor(MonetaTheme.Colors.textSecondary)
                    .lineLimit(1)
            }

            Text(CurrencyFormatterService.format(summary.balance, currency: currency))
                .font(MonetaTheme.Typography.sectionTitle.monospacedDigit())
                .foregroundColor(summary.balance < 0 ? MonetaTheme.Colors.expense : MonetaTheme.Colors.textPrimary)
                .lineLimit(1)
        }
        .frame(width: 176, alignment: .leading)
        .monetaCard(padding: MonetaTheme.Spacing.md, cornerRadius: MonetaTheme.Radius.md)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(summary.account.name), \(summary.account.institution)")
        .accessibilityValue(CurrencyFormatterService.format(summary.balance, currency: currency))
    }
}
