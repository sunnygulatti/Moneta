import Foundation
import SwiftUI

/// Distinguishes cash inflow from outflow.
enum TransactionType: String, CaseIterable, Codable, Identifiable {
    case expense
    case income

    var id: String { rawValue }

    var title: String {
        switch self {
        case .expense: return "Expense"
        case .income: return "Income"
        }
    }

    var systemImage: String {
        switch self {
        case .expense: return "arrow.up.right"
        case .income: return "arrow.down.left"
        }
    }
}

/// Domain categories with SF Symbols and semantic colors.
enum TransactionCategory: String, CaseIterable, Codable, Identifiable {
    case housing
    case groceries
    case dining
    case transport
    case utilities
    case health
    case shopping
    case entertainment
    case travel
    case salary
    case freelance
    case investments
    case other

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .housing: return "Housing"
        case .groceries: return "Groceries"
        case .dining: return "Dining"
        case .transport: return "Transport"
        case .utilities: return "Utilities"
        case .health: return "Health"
        case .shopping: return "Shopping"
        case .entertainment: return "Entertainment"
        case .travel: return "Travel"
        case .salary: return "Salary"
        case .freelance: return "Freelance"
        case .investments: return "Investments"
        case .other: return "Other"
        }
    }

    var systemImage: String {
        switch self {
        case .housing: return "house.fill"
        case .groceries: return "basket.fill"
        case .dining: return "fork.knife"
        case .transport: return "car.fill"
        case .utilities: return "bolt.fill"
        case .health: return "heart.fill"
        case .shopping: return "bag.fill"
        case .entertainment: return "tv.fill"
        case .travel: return "airplane"
        case .salary: return "briefcase.fill"
        case .freelance: return "laptopcomputer"
        case .investments: return "chart.line.uptrend.xyaxis"
        case .other: return "ellipsis.circle.fill"
        }
    }

    var tintColor: Color {
        switch self {
        case .housing: return Color(red: 0.24, green: 0.45, blue: 0.72)
        case .groceries: return Color(red: 0.18, green: 0.58, blue: 0.43)
        case .dining: return Color(red: 0.84, green: 0.45, blue: 0.24)
        case .transport: return Color(red: 0.35, green: 0.52, blue: 0.68)
        case .utilities: return Color(red: 0.78, green: 0.56, blue: 0.16)
        case .health: return Color(red: 0.79, green: 0.28, blue: 0.36)
        case .shopping: return Color(red: 0.56, green: 0.36, blue: 0.72)
        case .entertainment: return Color(red: 0.42, green: 0.44, blue: 0.78)
        case .travel: return Color(red: 0.16, green: 0.56, blue: 0.64)
        case .salary: return Color(red: 0.13, green: 0.54, blue: 0.39)
        case .freelance: return Color(red: 0.18, green: 0.50, blue: 0.62)
        case .investments: return Color(red: 0.22, green: 0.58, blue: 0.52)
        case .other: return Color.secondary
        }
    }

    static var expenseCategories: [TransactionCategory] {
        [.housing, .groceries, .dining, .transport, .utilities, .health, .shopping, .entertainment, .travel, .other]
    }

    static var incomeCategories: [TransactionCategory] {
        [.salary, .freelance, .investments, .other]
    }

    static func categories(for type: TransactionType) -> [TransactionCategory] {
        type == .expense ? expenseCategories : incomeCategories
    }
}

/// Core financial transaction record.
struct Transaction: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    var title: String
    var amount: Decimal
    var type: TransactionType
    var category: TransactionCategory
    var date: Date
    var accountID: UUID
    var note: String

    init(
        id: UUID = UUID(),
        title: String,
        amount: Decimal,
        type: TransactionType,
        category: TransactionCategory,
        date: Date,
        accountID: UUID,
        note: String = ""
    ) {
        self.id = id
        self.title = title
        self.amount = amount
        self.type = type
        self.category = category
        self.date = date
        self.accountID = accountID
        self.note = note
    }

    /// Signed amount: positive for income, negative for expense.
    var signedAmount: Decimal {
        type == .income ? amount : -amount
    }
}
