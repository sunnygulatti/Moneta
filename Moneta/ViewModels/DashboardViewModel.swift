import Foundation

/// Presentation data for an account card on the Dashboard.
struct AccountSummary: Identifiable, Equatable {
    let account: Account
    let balance: Decimal

    var id: UUID { account.id }
}

/// ViewModel powering the Dashboard tab.
@MainActor
final class DashboardViewModel: ObservableObject {
    private let referenceDate: Date

    init(referenceDate: Date = Date()) {
        self.referenceDate = referenceDate
    }

    func totalBalance(in store: AppStore) -> Decimal {
        FinancialCalculator.totalBalance(
            accounts: store.accounts,
            transactions: store.transactions
        )
    }

    func monthlyIncome(in store: AppStore) -> Decimal {
        FinancialCalculator.monthlyIncome(
            transactions: store.transactions,
            month: referenceDate
        )
    }

    func monthlyExpenses(in store: AppStore) -> Decimal {
        FinancialCalculator.monthlyExpenses(
            transactions: store.transactions,
            month: referenceDate
        )
    }

    func accountSummaries(in store: AppStore) -> [AccountSummary] {
        store.accounts.map { account in
            AccountSummary(
                account: account,
                balance: FinancialCalculator.accountBalance(
                    for: account,
                    transactions: store.transactions
                )
            )
        }
    }

    func weeklySpendingPoints(in store: AppStore) -> [DailySpendPoint] {
        FinancialCalculator.weeklySpendingPoints(
            transactions: store.transactions,
            referenceDate: referenceDate
        )
    }

    func topBudgetProgress(in store: AppStore, limit: Int = 3) -> [BudgetProgress] {
        Array(
            FinancialCalculator.budgetProgress(
                for: store.budgets,
                transactions: store.transactions,
                month: referenceDate
            )
            .prefix(limit)
        )
    }

    func recentTransactions(in store: AppStore, limit: Int = 5) -> [Transaction] {
        Array(
            store.transactions
                .sorted { $0.date > $1.date }
                .prefix(limit)
        )
    }
}
