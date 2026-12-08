import Foundation

/// Monthly spending target for a specific expense category.
struct Budget: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    var category: TransactionCategory
    var monthlyLimit: Decimal

    init(
        id: UUID = UUID(),
        category: TransactionCategory,
        monthlyLimit: Decimal
    ) {
        self.id = id
        self.category = category
        self.monthlyLimit = monthlyLimit
    }
}

/// Threshold status for a category budget.
enum BudgetStatus: Equatable {
    case onTrack
    case approachingLimit
    case overBudget

    var label: String {
        switch self {
        case .onTrack: return "On Track"
        case .approachingLimit: return "Near Limit"
        case .overBudget: return "Over Budget"
        }
    }
}

/// Computed monthly budget metrics for presentation.
struct BudgetProgress: Identifiable, Equatable {
    let budget: Budget
    let spent: Decimal

    var id: UUID { budget.id }

    var limit: Decimal { budget.monthlyLimit }

    var remaining: Decimal {
        limit - spent
    }

    var overAmount: Decimal {
        max(0, spent - limit)
    }

    var isOverBudget: Bool {
        spent > limit
    }

    /// Unclamped ratio (e.g., 1.15 means 115% of budget used).
    var utilizationRatio: Double {
        guard limit > 0 else { return spent > 0 ? 1.0 : 0.0 }
        let spentDouble = NSDecimalNumber(decimal: spent).doubleValue
        let limitDouble = NSDecimalNumber(decimal: limit).doubleValue
        return max(0, spentDouble / limitDouble)
    }

    /// Clamped 0...1 progress for visual progress bars.
    var clampedProgress: Double {
        min(1.0, utilizationRatio)
    }

    var status: BudgetStatus {
        if isOverBudget {
            return .overBudget
        } else if utilizationRatio >= 0.85 {
            return .approachingLimit
        } else {
            return .onTrack
        }
    }
}
