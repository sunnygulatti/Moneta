import Foundation

/// Filter options for transaction type.
enum TransactionTypeFilter: String, CaseIterable, Identifiable {
    case all
    case expense
    case income

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: return "All"
        case .expense: return "Expenses"
        case .income: return "Income"
        }
    }
}

/// Section grouping transactions by calendar day.
struct TransactionDaySection: Identifiable, Equatable {
    let date: Date
    let title: String
    let transactions: [Transaction]

    var id: Date { date }
}

/// ViewModel managing transaction search, filtering, and grouping.
@MainActor
final class TransactionsViewModel: ObservableObject {
    @Published var searchText: String = ""
    @Published var selectedType: TransactionTypeFilter = .all
    @Published var selectedCategory: TransactionCategory? = nil

    private let calendar: Calendar

    init(calendar: Calendar = .current) {
        self.calendar = calendar
    }

    var hasActiveFilters: Bool {
        !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || selectedType != .all
            || selectedCategory != nil
    }

    func clearFilters() {
        searchText = ""
        selectedType = .all
        selectedCategory = nil
    }

    func filteredTransactions(from transactions: [Transaction]) -> [Transaction] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        return transactions
            .filter { tx in
                switch selectedType {
                case .all: break
                case .expense: if tx.type != .expense { return false }
                case .income: if tx.type != .income { return false }
                }

                if let selectedCategory, tx.category != selectedCategory {
                    return false
                }

                if !query.isEmpty {
                    let matchesTitle = tx.title.lowercased().contains(query)
                    let matchesCategory = tx.category.displayName.lowercased().contains(query)
                    let matchesNote = tx.note.lowercased().contains(query)
                    if !matchesTitle && !matchesCategory && !matchesNote {
                        return false
                    }
                }

                return true
            }
            .sorted { $0.date > $1.date }
    }

    func groupedSections(from transactions: [Transaction]) -> [TransactionDaySection] {
        let filtered = filteredTransactions(from: transactions)
        let grouped = Dictionary(grouping: filtered) { tx in
            calendar.startOfDay(for: tx.date)
        }

        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none

        return grouped
            .map { day, items in
                let title: String
                if calendar.isDateInToday(day) {
                    title = "Today"
                } else if calendar.isDateInYesterday(day) {
                    title = "Yesterday"
                } else {
                    title = formatter.string(from: day)
                }
                return TransactionDaySection(
                    date: day,
                    title: title,
                    transactions: items.sorted { $0.date > $1.date }
                )
            }
            .sorted { $0.date > $1.date }
    }
}
