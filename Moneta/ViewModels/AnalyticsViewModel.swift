import Foundation

/// Timeframe options on the Analytics screen.
enum AnalyticsTimeframe: String, CaseIterable, Identifiable {
    case weekly
    case monthly

    var id: String { rawValue }

    var title: String {
        switch self {
        case .weekly: return "Weekly"
        case .monthly: return "Monthly"
        }
    }
}

/// ViewModel powering Analytics charts and category breakdowns.
@MainActor
final class AnalyticsViewModel: ObservableObject {
    @Published var timeframe: AnalyticsTimeframe = .monthly

    private let referenceDate: Date

    init(referenceDate: Date = Date()) {
        self.referenceDate = referenceDate
    }

    func weeklySpending(in store: AppStore) -> [DailySpendPoint] {
        FinancialCalculator.weeklySpendingPoints(
            transactions: store.transactions,
            referenceDate: referenceDate
        )
    }

    func monthlyCashFlow(in store: AppStore) -> [MonthlyCashFlowPoint] {
        FinancialCalculator.monthlyCashFlowPoints(
            transactions: store.transactions,
            monthsCount: 4,
            referenceDate: referenceDate
        )
    }

    func categoryBreakdown(in store: AppStore) -> [CategorySpendItem] {
        let monthScope: Date? = (timeframe == .monthly) ? referenceDate : nil
        return FinancialCalculator.categoryBreakdown(
            transactions: store.transactions,
            type: .expense,
            month: monthScope
        )
    }

    func totalIncome(in store: AppStore) -> Decimal {
        FinancialCalculator.monthlyIncome(
            transactions: store.transactions,
            month: referenceDate
        )
    }

    func totalExpenses(in store: AppStore) -> Decimal {
        FinancialCalculator.monthlyExpenses(
            transactions: store.transactions,
            month: referenceDate
        )
    }

    func savingsRate(in store: AppStore) -> Double {
        let income = totalIncome(in: store)
        guard income > 0 else { return 0 }
        let net = income - totalExpenses(in: store)
        let ratio = NSDecimalNumber(decimal: net).doubleValue / NSDecimalNumber(decimal: income).doubleValue
        return max(0, min(1, ratio))
    }
}
