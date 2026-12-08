import Foundation
import SwiftUI

/// Explicit asynchronous/operation state for UI feedback.
enum LoadState: Equatable {
    case idle
    case loading
    case loaded
    case failed(String)
}

/// Central observable state container injected across Moneta's MVVM hierarchy.
/// Enforces strict isolation between Demo Portfolio data and Personal Ledger persistence.
@MainActor
final class AppStore: ObservableObject {
    @Published private(set) var snapshot: FinanceSnapshot = .empty
    @Published var preferences: AppPreferences {
        didSet {
            persistence.savePreferences(preferences)
        }
    }
    @Published private(set) var loadState: LoadState = .idle
    @Published var bannerMessage: ToastMessage?

    private let persistence: FinancePersistenceProtocol

    init(persistence: FinancePersistenceProtocol = FileFinancePersistenceService()) {
        self.persistence = persistence
        self.preferences = persistence.loadPreferences()
        loadActiveWorkspace()
    }

    var accounts: [Account] { snapshot.accounts }
    var transactions: [Transaction] { snapshot.transactions }
    var budgets: [Budget] { snapshot.budgets }
    var currency: CurrencyCode { preferences.currency }
    var dataMode: DataMode { preferences.dataMode }

    // MARK: - Workspace Loading

    func loadActiveWorkspace() {
        loadState = .loading
        switch preferences.dataMode {
        case .demo:
            snapshot = DemoDataProvider.makeSnapshot()
            loadState = .loaded
        case .personal:
            do {
                snapshot = try persistence.loadPersonalSnapshot()
                loadState = .loaded
            } catch {
                snapshot = DemoDataProvider.makePersonalStarterSnapshot()
                loadState = .failed(error.localizedDescription)
            }
        }
    }

    func switchDataMode(to mode: DataMode) {
        guard preferences.dataMode != mode else { return }
        preferences.dataMode = mode
        loadActiveWorkspace()
        showBanner(
            title: "Switched to \(mode.title)",
            style: .success
        )
    }

    func resetDemoData() {
        guard preferences.dataMode == .demo else { return }
        snapshot = DemoDataProvider.makeSnapshot()
        showBanner(title: "Demo data restored", style: .success)
    }

    func clearPersonalData() {
        do {
            try persistence.clearPersonalSnapshot()
            if preferences.dataMode == .personal {
                snapshot = DemoDataProvider.makePersonalStarterSnapshot()
            }
            showBanner(title: "Personal data cleared", style: .success)
        } catch {
            showBanner(title: error.localizedDescription, style: .error)
        }
    }

    // MARK: - Transactions CRUD

    func addTransaction(_ transaction: Transaction) {
        snapshot.transactions.append(transaction)
        snapshot.transactions.sort { $0.date > $1.date }
        persistIfPersonal()
        showBanner(title: "Transaction saved", style: .success)
    }

    func updateTransaction(_ transaction: Transaction) {
        guard let index = snapshot.transactions.firstIndex(where: { $0.id == transaction.id }) else {
            return
        }
        snapshot.transactions[index] = transaction
        snapshot.transactions.sort { $0.date > $1.date }
        persistIfPersonal()
        showBanner(title: "Transaction updated", style: .success)
    }

    func deleteTransaction(id: UUID) {
        snapshot.transactions.removeAll { $0.id == id }
        persistIfPersonal()
        showBanner(title: "Transaction deleted", style: .info)
    }

    // MARK: - Budgets CRUD

    func upsertBudget(category: TransactionCategory, monthlyLimit: Decimal) {
        if let index = snapshot.budgets.firstIndex(where: { $0.category == category }) {
            snapshot.budgets[index].monthlyLimit = monthlyLimit
        } else {
            snapshot.budgets.append(Budget(category: category, monthlyLimit: monthlyLimit))
        }
        persistIfPersonal()
        showBanner(title: "Budget saved", style: .success)
    }

    func deleteBudget(id: UUID) {
        snapshot.budgets.removeAll { $0.id == id }
        persistIfPersonal()
        showBanner(title: "Budget removed", style: .info)
    }

    // MARK: - Helpers

    func account(for id: UUID) -> Account? {
        snapshot.accounts.first { $0.id == id }
    }

    func dismissBanner() {
        bannerMessage = nil
    }

    private func persistIfPersonal() {
        guard preferences.dataMode == .personal else { return }
        do {
            try persistence.savePersonalSnapshot(snapshot)
        } catch {
            showBanner(title: error.localizedDescription, style: .error)
        }
    }

    private func showBanner(title: String, style: ToastStyle) {
        bannerMessage = ToastMessage(title: title, style: style)
    }
}

enum ToastStyle: Equatable {
    case success
    case info
    case error
}

struct ToastMessage: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let style: ToastStyle
}
