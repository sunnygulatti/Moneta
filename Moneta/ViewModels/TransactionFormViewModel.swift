import Foundation

/// ViewModel for creating or editing a transaction with structured validation.
@MainActor
final class TransactionFormViewModel: ObservableObject {
    @Published var title: String
    @Published var amountText: String
    @Published var type: TransactionType {
        didSet {
            let validCategories = TransactionCategory.categories(for: type)
            if !validCategories.contains(category), let first = validCategories.first {
                category = first
            }
        }
    }
    @Published var category: TransactionCategory
    @Published var date: Date
    @Published var accountID: UUID?
    @Published var note: String
    @Published var validationResult = FormValidationResult()

    private let editingTransactionID: UUID?

    var isEditing: Bool { editingTransactionID != nil }

    var availableCategories: [TransactionCategory] {
        TransactionCategory.categories(for: type)
    }

    init(
        transaction: Transaction? = nil,
        defaultAccountID: UUID?
    ) {
        self.editingTransactionID = transaction?.id
        self.title = transaction?.title ?? ""
        if let amount = transaction?.amount {
            self.amountText = NSDecimalNumber(decimal: amount).stringValue
        } else {
            self.amountText = ""
        }
        let initialType = transaction?.type ?? .expense
        self.type = initialType
        self.category = transaction?.category ?? (initialType == .expense ? .groceries : .salary)
        self.date = transaction?.date ?? Date()
        self.accountID = transaction?.accountID ?? defaultAccountID
        self.note = transaction?.note ?? ""
    }

    func buildValidatedTransaction() -> Transaction? {
        let (result, parsedAmount) = TransactionValidator.validate(
            title: title,
            amountText: amountText,
            accountID: accountID
        )
        validationResult = result

        guard result.isValid, let amount = parsedAmount, let accountID else {
            return nil
        }

        return Transaction(
            id: editingTransactionID ?? UUID(),
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            amount: amount,
            type: type,
            category: category,
            date: date,
            accountID: accountID,
            note: note.trimmingCharacters(in: .whitespacesAndNewlines)
        )
    }
}
