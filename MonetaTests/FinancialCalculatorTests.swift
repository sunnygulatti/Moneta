import XCTest
@testable import Moneta

final class FinancialCalculatorTests: XCTestCase {

    private var fixedCalendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .current
        return calendar
    }

    private func makeDate(year: Int, month: Int, day: Int) -> Date {
        let components = DateComponents(year: year, month: month, day: day, hour: 12)
        return fixedCalendar.date(from: components) ?? Date()
    }

    func testAccountAndTotalBalances() {
        let checking = Account(
            name: "Checking",
            institution: "Bank A",
            type: .checking,
            openingBalance: 1000,
            lastFourDigits: "1111"
        )
        let credit = Account(
            name: "Credit",
            institution: "Bank B",
            type: .credit,
            openingBalance: -200,
            lastFourDigits: "2222"
        )

        let date = makeDate(year: 2026, month: 5, day: 10)
        let transactions = [
            Transaction(title: "Salary", amount: 2500, type: .income, category: .salary, date: date, accountID: checking.id),
            Transaction(title: "Rent", amount: 1200, type: .expense, category: .housing, date: date, accountID: checking.id),
            Transaction(title: "Dinner", amount: 85.50, type: .expense, category: .dining, date: date, accountID: credit.id)
        ]

        XCTAssertEqual(FinancialCalculator.accountBalance(for: checking, transactions: transactions), Decimal(2300))
        XCTAssertEqual(FinancialCalculator.accountBalance(for: credit, transactions: transactions), Decimal(string: "-285.50"))
        XCTAssertEqual(FinancialCalculator.totalBalance(accounts: [checking, credit], transactions: transactions), Decimal(string: "2014.50"))
    }

    func testMonthlyIncomeExpensesAndNetScopedToTargetMonth() {
        let accountID = UUID()
        let mayDate = makeDate(year: 2026, month: 5, day: 15)
        let aprilDate = makeDate(year: 2026, month: 4, day: 20)

        let transactions = [
            Transaction(title: "May Salary", amount: 5000, type: .income, category: .salary, date: mayDate, accountID: accountID),
            Transaction(title: "May Groceries", amount: 320, type: .expense, category: .groceries, date: mayDate, accountID: accountID),
            Transaction(title: "May Transport", amount: 80, type: .expense, category: .transport, date: mayDate, accountID: accountID),
            Transaction(title: "April Bonus", amount: 1500, type: .income, category: .freelance, date: aprilDate, accountID: accountID),
            Transaction(title: "April Travel", amount: 900, type: .expense, category: .travel, date: aprilDate, accountID: accountID)
        ]

        XCTAssertEqual(
            FinancialCalculator.monthlyIncome(transactions: transactions, month: mayDate, calendar: fixedCalendar),
            Decimal(5000)
        )
        XCTAssertEqual(
            FinancialCalculator.monthlyExpenses(transactions: transactions, month: mayDate, calendar: fixedCalendar),
            Decimal(400)
        )
        XCTAssertEqual(
            FinancialCalculator.monthlyNet(transactions: transactions, month: mayDate, calendar: fixedCalendar),
            Decimal(4600)
        )
    }

    func testBudgetProgressThresholdsAndOverBudgetSorting() {
        let accountID = UUID()
        let mayDate = makeDate(year: 2026, month: 5, day: 12)

        let budgets = [
            Budget(category: .groceries, monthlyLimit: 500),   // 200 spent -> 40% (onTrack)
            Budget(category: .utilities, monthlyLimit: 200),   // 180 spent -> 90% (approachingLimit)
            Budget(category: .dining, monthlyLimit: 150)       // 195 spent -> 130% (overBudget)
        ]

        let transactions = [
            Transaction(title: "Market", amount: 200, type: .expense, category: .groceries, date: mayDate, accountID: accountID),
            Transaction(title: "Electric", amount: 180, type: .expense, category: .utilities, date: mayDate, accountID: accountID),
            Transaction(title: "Restaurant", amount: 195, type: .expense, category: .dining, date: mayDate, accountID: accountID),
            Transaction(title: "Salary", amount: 4000, type: .income, category: .salary, date: mayDate, accountID: accountID)
        ]

        let results = FinancialCalculator.budgetProgress(
            for: budgets,
            transactions: transactions,
            month: mayDate,
            calendar: fixedCalendar
        )

        XCTAssertEqual(results.count, 3)

        // Over-budget item should be sorted first
        let dining = results[0]
        XCTAssertEqual(dining.budget.category, .dining)
        XCTAssertTrue(dining.isOverBudget)
        XCTAssertEqual(dining.status, .overBudget)
        XCTAssertEqual(dining.overAmount, Decimal(45))
        XCTAssertEqual(dining.remaining, Decimal(-45))
        XCTAssertEqual(dining.clampedProgress, 1.0, accuracy: 0.0001)

        let utilities = results[1]
        XCTAssertEqual(utilities.budget.category, .utilities)
        XCTAssertEqual(utilities.status, .approachingLimit)
        XCTAssertEqual(utilities.remaining, Decimal(20))

        let groceries = results[2]
        XCTAssertEqual(groceries.budget.category, .groceries)
        XCTAssertEqual(groceries.status, .onTrack)
        XCTAssertEqual(groceries.remaining, Decimal(300))
    }

    func testCategoryBreakdownShares() {
        let accountID = UUID()
        let date = makeDate(year: 2026, month: 5, day: 18)

        let transactions = [
            Transaction(title: "Rent", amount: 750, type: .expense, category: .housing, date: date, accountID: accountID),
            Transaction(title: "Food", amount: 250, type: .expense, category: .groceries, date: date, accountID: accountID)
        ]

        let breakdown = FinancialCalculator.categoryBreakdown(
            transactions: transactions,
            type: .expense,
            month: date,
            calendar: fixedCalendar
        )

        XCTAssertEqual(breakdown.count, 2)
        XCTAssertEqual(breakdown[0].category, .housing)
        XCTAssertEqual(breakdown[0].share, 0.75, accuracy: 0.0001)
        XCTAssertEqual(breakdown[1].category, .groceries)
        XCTAssertEqual(breakdown[1].share, 0.25, accuracy: 0.0001)
    }

    func testWeeklySpendingPointsReturnsSevenDays() {
        let accountID = UUID()
        let reference = makeDate(year: 2026, month: 5, day: 10)
        let twoDaysAgo = makeDate(year: 2026, month: 5, day: 8)

        let transactions = [
            Transaction(title: "Coffee", amount: 12, type: .expense, category: .dining, date: reference, accountID: accountID),
            Transaction(title: "Lunch", amount: 28, type: .expense, category: .dining, date: twoDaysAgo, accountID: accountID)
        ]

        let points = FinancialCalculator.weeklySpendingPoints(
            transactions: transactions,
            referenceDate: reference,
            calendar: fixedCalendar
        )

        XCTAssertEqual(points.count, 7)
        XCTAssertEqual(points.last?.total, Decimal(12))
        XCTAssertEqual(points[4].total, Decimal(28))
    }
}
