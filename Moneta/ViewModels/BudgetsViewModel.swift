import Foundation

/// ViewModel for the Budgets tab and budget creation/editing.
@MainActor
final class BudgetsViewModel: ObservableObject {
    private let referenceDate: Date

    init(referenceDate: Date = Date()) {
        self.referenceDate = referenceDate
    }

    func budgetProgressList(in store: AppStore) -> [BudgetProgress] {
        FinancialCalculator.budgetProgress(
            for: store.budgets,
            transactions: store.transactions,
            month: referenceDate
        )
    }

    func totalBudgeted(in store: AppStore) -> Decimal {
        store.budgets.reduce(Decimal.zero) { $0 + $1.monthlyLimit }
    }

    func totalSpentInBudgets(in store: AppStore) -> Decimal {
        budgetProgressList(in: store).reduce(Decimal.zero) { $0 + $1.spent }
    }

    func totalRemaining(in store: AppStore) -> Decimal {
        totalBudgeted(in: store) - totalSpentInBudgets(in: store)
    }

    func overBudgetCount(in store: AppStore) -> Int {
        budgetProgressList(in: store).filter(\.isOverBudget).count
    }

    func unbudgetedExpenseCategories(in store: AppStore) -> [TransactionCategory] {
        let existing = Set(store.budgets.map(\.category))
        return TransactionCategory.expenseCategories.filter { !existing.contains($0) }
    }
}
