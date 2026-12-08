import Foundation
import SwiftUI

/// Classification of financial accounts.
enum AccountType: String, CaseIterable, Codable, Identifiable {
    case checking
    case savings
    case credit
    case investment

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .checking: return "Checking"
        case .savings: return "Savings"
        case .credit: return "Credit Card"
        case .investment: return "Investment"
        }
    }

    var systemImage: String {
        switch self {
        case .checking: return "building.columns.fill"
        case .savings: return "banknote.fill"
        case .credit: return "creditcard.fill"
        case .investment: return "chart.pie.fill"
        }
    }

    var accentColor: Color {
        switch self {
        case .checking: return Color(red: 0.14, green: 0.48, blue: 0.44)
        case .savings: return Color(red: 0.22, green: 0.45, blue: 0.68)
        case .credit: return Color(red: 0.42, green: 0.36, blue: 0.62)
        case .investment: return Color(red: 0.18, green: 0.56, blue: 0.38)
        }
    }
}

/// Represents a user's financial account with an opening balance.
/// Current balance is computed dynamically from `openingBalance` plus associated transactions.
struct Account: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    var name: String
    var institution: String
    var type: AccountType
    var openingBalance: Decimal
    var lastFourDigits: String

    init(
        id: UUID = UUID(),
        name: String,
        institution: String,
        type: AccountType,
        openingBalance: Decimal,
        lastFourDigits: String
    ) {
        self.id = id
        self.name = name
        self.institution = institution
        self.type = type
        self.openingBalance = openingBalance
        self.lastFourDigits = lastFourDigits
    }
}
