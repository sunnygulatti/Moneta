import XCTest
@testable import Moneta

final class PersistenceAndStoreTests: XCTestCase {

    func testFilePersistenceRoundTripAndClear() throws {
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("MonetaTests-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }

        let service = FileFinancePersistenceService(storageDirectoryURL: tempDir)
        let account = Account(
            name: "Main Checking",
            institution: "Test Bank",
            type: .checking,
            openingBalance: 1500,
            lastFourDigits: "9999"
        )
        let fixedDate = Date(timeIntervalSince1970: 1_770_000_000)
        let tx = Transaction(
            title: "Test Deposit",
            amount: 300,
            type: .income,
            category: .salary,
            date: fixedDate,
            accountID: account.id
        )
        let budget = Budget(category: .groceries, monthlyLimit: 400)

        let snapshot = FinanceSnapshot(accounts: [account], transactions: [tx], budgets: [budget])
        try service.savePersonalSnapshot(snapshot)

        let loaded = try service.loadPersonalSnapshot()
        XCTAssertEqual(loaded, snapshot)

        try service.clearPersonalSnapshot()
        let afterClear = try service.loadPersonalSnapshot()
        XCTAssertTrue(afterClear.transactions.isEmpty)
        XCTAssertTrue(afterClear.budgets.isEmpty)
    }

    @MainActor
    func testDemoAndPersonalWorkspacesRemainStrictlyIsolated() {
        let persistence = InMemoryFinancePersistenceService(
            personalSnapshot: DemoDataProvider.makePersonalStarterSnapshot(),
            preferences: AppPreferences(appearance: .system, currency: .usd, dataMode: .demo)
        )
        let store = AppStore(persistence: persistence)

        XCTAssertEqual(store.dataMode, .demo)
        XCTAssertFalse(store.transactions.isEmpty)

        // Add a transaction while in Demo mode
        let demoAccountID = store.accounts[0].id
        store.addTransaction(
            Transaction(
                title: "Demo Only Item",
                amount: 99,
                type: .expense,
                category: .other,
                date: Date(),
                accountID: demoAccountID
            )
        )
        XCTAssertTrue(store.transactions.contains { $0.title == "Demo Only Item" })

        // Switch to Personal mode -> should not contain Demo data
        store.switchDataMode(to: .personal)
        XCTAssertEqual(store.dataMode, .personal)
        XCTAssertTrue(store.transactions.isEmpty)

        // Add a personal transaction and verify it persists in memory store
        let personalAccountID = store.accounts[0].id
        store.addTransaction(
            Transaction(
                title: "Personal Groceries",
                amount: 42,
                type: .expense,
                category: .groceries,
                date: Date(),
                accountID: personalAccountID
            )
        )
        XCTAssertEqual(persistence.personalSnapshot.transactions.count, 1)
        XCTAssertEqual(persistence.personalSnapshot.transactions.first?.title, "Personal Groceries")
    }
}
