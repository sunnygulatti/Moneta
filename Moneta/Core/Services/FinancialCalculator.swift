import Foundation

/// Aggregated spending for a category, used in charts and breakdowns.
struct CategorySpendItem: Identifiable, Equatable {
    let category: TransactionCategory
    let total: Decimal
    let share: Double

    var id: TransactionCategory { category }
}

/// Daily spending point for 7-day charts.
struct DailySpendPoint: Identifiable, Equatable {
    let date: Date
    let label: String
    let total: Decimal

    var id: Date { date }
}

/// Monthly income vs. expense summary point for trend charts.
struct MonthlyCashFlowPoint: Identifiable, Equatable {
    let monthStart: Date
    let label: String
    let income: Decimal
    let expense: Decimal

    var id: Date { monthStart }

    var net: Decimal { income - expense }
}

/// Pure, deterministic financial calculation engine.
/// All methods are side-effect free for predictable unit testing.
enum FinancialCalculator {

    // MARK: - Balances

    static func accountBalance(for account: Account, transactions: [Transaction]) -> Decimal {
        let delta = transactions
            .filter { $0.accountID == account.id }
            .reduce(Decimal.zero) { $0 + $1.signedAmount }
        return account.openingBalance + delta
    }

    static func totalBalance(accounts: [Account], transactions: [Transaction]) -> Decimal {
        accounts.reduce(Decimal.zero) { partial, account in
            partial + accountBalance(for: account, transactions: transactions)
        }
    }

    // MARK: - Monthly Totals

    static func transactions(
        inMonthOf referenceDate: Date,
        from transactions: [Transaction],
        calendar: Calendar = .current
    ) -> [Transaction] {
        transactions.filter { calendar.isDate($0.date, equalTo: referenceDate, toGranularity: .month) }
    }

    static func monthlyIncome(
        transactions: [Transaction],
        month: Date = Date(),
        calendar: Calendar = .current
    ) -> Decimal {
        self.transactions(inMonthOf: month, from: transactions, calendar: calendar)
            .filter { $0.type == .income }
            .reduce(Decimal.zero) { $0 + $1.amount }
    }

    static func monthlyExpenses(
        transactions: [Transaction],
        month: Date = Date(),
        calendar: Calendar = .current
    ) -> Decimal {
        self.transactions(inMonthOf: month, from: transactions, calendar: calendar)
            .filter { $0.type == .expense }
            .reduce(Decimal.zero) { $0 + $1.amount }
    }

    static func monthlyNet(
        transactions: [Transaction],
        month: Date = Date(),
        calendar: Calendar = .current
    ) -> Decimal {
        monthlyIncome(transactions: transactions, month: month, calendar: calendar)
            - monthlyExpenses(transactions: transactions, month: month, calendar: calendar)
    }

    // MARK: - Budgets

    static func budgetProgress(
        for budgets: [Budget],
        transactions: [Transaction],
        month: Date = Date(),
        calendar: Calendar = .current
    ) -> [BudgetProgress] {
        let monthExpenses = self.transactions(inMonthOf: month, from: transactions, calendar: calendar)
            .filter { $0.type == .expense }

        return budgets
            .map { budget in
                let spent = monthExpenses
                    .filter { $0.category == budget.category }
                    .reduce(Decimal.zero) { $0 + $1.amount }
                return BudgetProgress(budget: budget, spent: spent)
            }
            .sorted { lhs, rhs in
                if lhs.isOverBudget != rhs.isOverBudget {
                    return lhs.isOverBudget && !rhs.isOverBudget
                }
                return lhs.utilizationRatio > rhs.utilizationRatio
            }
    }

    // MARK: - Analytics & Charts

    static func categoryBreakdown(
        transactions: [Transaction],
        type: TransactionType = .expense,
        month: Date? = Date(),
        calendar: Calendar = .current
    ) -> [CategorySpendItem] {
        let scoped: [Transaction]
        if let month {
            scoped = self.transactions(inMonthOf: month, from: transactions, calendar: calendar)
                .filter { $0.type == type }
        } else {
            scoped = transactions.filter { $0.type == type }
        }

        let grandTotal = scoped.reduce(Decimal.zero) { $0 + $1.amount }
        guard grandTotal > 0 else { return [] }

        var grouped: [TransactionCategory: Decimal] = [:]
        for tx in scoped {
            grouped[tx.category, default: .zero] += tx.amount
        }

        let grandTotalDouble = NSDecimalNumber(decimal: grandTotal).doubleValue

        return grouped
            .map { category, total in
                let share = NSDecimalNumber(decimal: total).doubleValue / grandTotalDouble
                return CategorySpendItem(category: category, total: total, share: share)
            }
            .sorted { $0.total > $1.total }
    }

    static func weeklySpendingPoints(
        transactions: [Transaction],
        referenceDate: Date = Date(),
        calendar: Calendar = .current
    ) -> [DailySpendPoint] {
        let dayFormatter = DateFormatter()
        dayFormatter.dateFormat = "EEE"

        let endDay = calendar.startOfDay(for: referenceDate)

        return (0..<7).reversed().compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: endDay) else {
                return nil
            }
            let total = transactions
                .filter { $0.type == .expense && calendar.isDate($0.date, inSameDayAs: day) }
                .reduce(Decimal.zero) { $0 + $1.amount }

            return DailySpendPoint(
                date: day,
                label: dayFormatter.string(from: day),
                total: total
            )
        }
    }

    static func monthlyCashFlowPoints(
        transactions: [Transaction],
        monthsCount: Int = 6,
        referenceDate: Date = Date(),
        calendar: Calendar = .current
    ) -> [MonthlyCashFlowPoint] {
        guard monthsCount > 0 else { return [] }

        let monthFormatter = DateFormatter()
        monthFormatter.dateFormat = "MMM"

        let currentMonthStart = calendar.date(
            from: calendar.dateComponents([.year, .month], from: referenceDate)
        ) ?? referenceDate

        return (0..<monthsCount).reversed().compactMap { offset in
            guard let monthStart = calendar.date(byAdding: .month, value: -offset, to: currentMonthStart) else {
                return nil
            }
            let income = monthlyIncome(transactions: transactions, month: monthStart, calendar: calendar)
            let expense = monthlyExpenses(transactions: transactions, month: monthStart, calendar: calendar)

            return MonthlyCashFlowPoint(
                monthStart: monthStart,
                label: monthFormatter.string(from: monthStart),
                income: income,
                expense: expense
            )
        }
    }
}
