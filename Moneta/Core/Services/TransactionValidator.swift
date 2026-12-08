import Foundation

/// Validation result for transaction and budget forms.
struct FormValidationResult: Equatable {
    var titleError: String?
    var amountError: String?
    var accountError: String?

    var isValid: Bool {
        titleError == nil && amountError == nil && accountError == nil
    }
}

/// Validates user input before persisting financial records.
enum TransactionValidator {
    static let maxTitleLength = 60
    static let maxAmount: Decimal = 1_000_000_000

    static func validate(
        title: String,
        amountText: String,
        accountID: UUID?
    ) -> (result: FormValidationResult, parsedAmount: Decimal?) {
        var result = FormValidationResult()
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)

        if trimmedTitle.isEmpty {
            result.titleError = "Enter a short description for this transaction."
        } else if trimmedTitle.count > maxTitleLength {
            result.titleError = "Title must be \(maxTitleLength) characters or fewer."
        }

        let normalizedAmount = amountText
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: ",", with: ".")

        var parsedAmount: Decimal?
        if normalizedAmount.isEmpty {
            result.amountError = "Enter an amount."
        } else if let decimal = Decimal(string: normalizedAmount), decimal > 0 {
            if decimal > maxAmount {
                result.amountError = "Amount exceeds the maximum supported limit."
            } else {
                parsedAmount = decimal
            }
        } else {
            result.amountError = "Enter a valid positive number."
        }

        if accountID == nil {
            result.accountError = "Select an account."
        }

        return (result, parsedAmount)
    }

    static func validateBudgetLimit(_ limitText: String) -> (error: String?, parsedLimit: Decimal?) {
        let normalized = limitText
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: ",", with: ".")

        guard !normalized.isEmpty else {
            return ("Enter a monthly budget limit.", nil)
        }

        guard let decimal = Decimal(string: normalized), decimal > 0 else {
            return ("Budget limit must be greater than zero.", nil)
        }

        guard decimal <= maxAmount else {
            return ("Budget limit exceeds the maximum supported value.", nil)
        }

        return (nil, decimal)
    }
}
