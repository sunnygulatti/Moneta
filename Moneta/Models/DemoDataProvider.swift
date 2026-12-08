import Foundation

/// Snapshot of all financial domain data for a workspace (Demo or Personal).
struct FinanceSnapshot: Codable, Equatable {
    var accounts: [Account]
    var transactions: [Transaction]
    var budgets: [Budget]

    static let empty = FinanceSnapshot(accounts: [], transactions: [], budgets: [])
}

/// Provides deterministic, realistic sample data for demonstration and SwiftUI Previews.
/// Completely isolated from the user's persisted Personal Ledger.
enum DemoDataProvider {
    static let checkingID = UUID(uuidString: "11111111-1111-1111-1111-111111111111") ?? UUID()
    static let savingsID = UUID(uuidString: "22222222-2222-2222-2222-222222222222") ?? UUID()
    static let creditID = UUID(uuidString: "33333333-3333-3333-3333-333333333333") ?? UUID()

    static func makeSnapshot(referenceDate: Date = Date()) -> FinanceSnapshot {
        let calendar = Calendar.current

        func daysAgo(_ days: Int) -> Date {
            calendar.date(byAdding: .day, value: -days, to: referenceDate) ?? referenceDate
        }

        let accounts: [Account] = [
            Account(
                id: checkingID,
                name: "Everyday Checking",
                institution: "Mercury Bank",
                type: .checking,
                openingBalance: 4_850.00,
                lastFourDigits: "4821"
            ),
            Account(
                id: savingsID,
                name: "High-Yield Reserve",
                institution: "Wealthfront",
                type: .savings,
                openingBalance: 18_400.00,
                lastFourDigits: "9014"
            ),
            Account(
                id: creditID,
                name: "Sapphire Preferred",
                institution: "Chase",
                type: .credit,
                openingBalance: -420.00,
                lastFourDigits: "7732"
            )
        ]

        let transactions: [Transaction] = [
            // Current month income
            Transaction(
                title: "Product Design Retainer",
                amount: 4_600.00,
                type: .income,
                category: .freelance,
                date: daysAgo(1),
                accountID: checkingID,
                note: "Monthly client retainer — Q4"
            ),
            Transaction(
                title: "Engineering Salary",
                amount: 3_400.00,
                type: .income,
                category: .salary,
                date: daysAgo(10),
                accountID: checkingID,
                note: "Direct deposit"
            ),
            Transaction(
                title: "Index Fund Dividend",
                amount: 215.50,
                type: .income,
                category: .investments,
                date: daysAgo(14),
                accountID: savingsID,
                note: "Quarterly distribution"
            ),

            // Current month expenses
            Transaction(
                title: "Apartment Rent",
                amount: 1_950.00,
                type: .expense,
                category: .housing,
                date: daysAgo(2),
                accountID: checkingID,
                note: "Monthly lease"
            ),
            Transaction(
                title: "Whole Foods Market",
                amount: 148.40,
                type: .expense,
                category: .groceries,
                date: daysAgo(1),
                accountID: creditID,
                note: "Weekly produce & pantry"
            ),
            Transaction(
                title: "Trader Joe's",
                amount: 94.20,
                type: .expense,
                category: .groceries,
                date: daysAgo(6),
                accountID: creditID,
                note: "Groceries"
            ),
            Transaction(
                title: "Blue Bottle Coffee",
                amount: 14.50,
                type: .expense,
                category: .dining,
                date: daysAgo(0),
                accountID: creditID,
                note: "Client catch-up"
            ),
            Transaction(
                title: "Osteria Mozza",
                amount: 136.00,
                type: .expense,
                category: .dining,
                date: daysAgo(3),
                accountID: creditID,
                note: "Dinner"
            ),
            Transaction(
                title: "Sweetgreen",
                amount: 22.80,
                type: .expense,
                category: .dining,
                date: daysAgo(5),
                accountID: creditID,
                note: "Lunch"
            ),
            Transaction(
                title: "Ramen Nagi",
                amount: 48.00,
                type: .expense,
                category: .dining,
                date: daysAgo(8),
                accountID: creditID,
                note: "Weekend dinner"
            ),
            Transaction(
                title: "Metro Transit Pass",
                amount: 82.00,
                type: .expense,
                category: .transport,
                date: daysAgo(4),
                accountID: checkingID,
                note: "Monthly commuter pass"
            ),
            Transaction(
                title: "Uber Airport Ride",
                amount: 54.60,
                type: .expense,
                category: .transport,
                date: daysAgo(9),
                accountID: creditID,
                note: "Terminal transfer"
            ),
            Transaction(
                title: "ConEdison Electric",
                amount: 118.30,
                type: .expense,
                category: .utilities,
                date: daysAgo(7),
                accountID: checkingID,
                note: "Monthly bill"
            ),
            Transaction(
                title: "Fiber Internet",
                amount: 75.00,
                type: .expense,
                category: .utilities,
                date: daysAgo(11),
                accountID: checkingID,
                note: "Gigabit plan"
            ),
            Transaction(
                title: "Equinox Membership",
                amount: 220.00,
                type: .expense,
                category: .health,
                date: daysAgo(12),
                accountID: creditID,
                note: "Monthly fitness"
            ),
            Transaction(
                title: "Apple Store",
                amount: 249.00,
                type: .expense,
                category: .shopping,
                date: daysAgo(5),
                accountID: creditID,
                note: "AirPods replacement"
            ),
            Transaction(
                title: "Spotify & iCloud+",
                amount: 24.98,
                type: .expense,
                category: .entertainment,
                date: daysAgo(6),
                accountID: creditID,
                note: "Subscriptions"
            ),

            // Prior month history for Analytics trends
            Transaction(
                title: "Engineering Salary",
                amount: 3_400.00,
                type: .income,
                category: .salary,
                date: daysAgo(35),
                accountID: checkingID
            ),
            Transaction(
                title: "iOS Consulting Sprint",
                amount: 3_800.00,
                type: .income,
                category: .freelance,
                date: daysAgo(40),
                accountID: checkingID
            ),
            Transaction(
                title: "Apartment Rent",
                amount: 1_950.00,
                type: .expense,
                category: .housing,
                date: daysAgo(33),
                accountID: checkingID
            ),
            Transaction(
                title: "Whole Foods Market",
                amount: 290.00,
                type: .expense,
                category: .groceries,
                date: daysAgo(36),
                accountID: creditID
            ),
            Transaction(
                title: "Weekend Getaway",
                amount: 460.00,
                type: .expense,
                category: .travel,
                date: daysAgo(42),
                accountID: creditID
            ),
            Transaction(
                title: "Two Months Ago Salary",
                amount: 6_800.00,
                type: .income,
                category: .salary,
                date: daysAgo(65),
                accountID: checkingID
            ),
            Transaction(
                title: "Prior Rent & Utilities",
                amount: 2_140.00,
                type: .expense,
                category: .housing,
                date: daysAgo(64),
                accountID: checkingID
            ),
            Transaction(
                title: "Dining & Groceries",
                amount: 680.00,
                type: .expense,
                category: .groceries,
                date: daysAgo(68),
                accountID: creditID
            )
        ]

        let budgets: [Budget] = [
            Budget(category: .housing, monthlyLimit: 2_000.00),
            Budget(category: .groceries, monthlyLimit: 450.00),
            Budget(category: .dining, monthlyLimit: 200.00), // Intentionally over/near to showcase warning/over-budget UI
            Budget(category: .transport, monthlyLimit: 180.00),
            Budget(category: .utilities, monthlyLimit: 220.00),
            Budget(category: .shopping, monthlyLimit: 250.00)
        ]

        return FinanceSnapshot(
            accounts: accounts,
            transactions: transactions,
            budgets: budgets
        )
    }

    /// Default starter accounts/budgets when a user switches to Personal Ledger for the first time
    /// so they can immediately add transactions without an unusable empty account picker.
    static func makePersonalStarterSnapshot() -> FinanceSnapshot {
        let cashAccount = Account(
            name: "Main Checking",
            institution: "Personal Bank",
            type: .checking,
            openingBalance: 0,
            lastFourDigits: "0001"
        )
        let savingsAccount = Account(
            name: "Savings",
            institution: "Personal Bank",
            type: .savings,
            openingBalance: 0,
            lastFourDigits: "0002"
        )
        return FinanceSnapshot(
            accounts: [cashAccount, savingsAccount],
            transactions: [],
            budgets: []
        )
    }
}
