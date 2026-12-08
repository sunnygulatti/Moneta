import SwiftUI

/// Modal form for adding or editing a transaction with inline validation.
struct TransactionFormView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: AppStore

    @StateObject private var viewModel: TransactionFormViewModel
    let onSave: (Transaction) -> Void

    init(
        transaction: Transaction? = nil,
        defaultAccountID: UUID?,
        onSave: @escaping (Transaction) -> Void
    ) {
        _viewModel = StateObject(
            wrappedValue: TransactionFormViewModel(
                transaction: transaction,
                defaultAccountID: defaultAccountID
            )
        )
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Type", selection: $viewModel.type) {
                        ForEach(TransactionType.allCases) { type in
                            Text(type.title).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                }

                Section("Amount") {
                    HStack(spacing: MonetaTheme.Spacing.xs) {
                        Text(store.currency.symbol)
                            .font(.title2.weight(.semibold))
                            .foregroundColor(MonetaTheme.Colors.textSecondary)

                        TextField("0.00", text: $viewModel.amountText)
                            .font(.title2.weight(.semibold).monospacedDigit())
                            .keyboardType(.decimalPad)
                            .accessibilityLabel("Transaction amount")
                    }

                    if let amountError = viewModel.validationResult.amountError {
                        Text(amountError)
                            .font(MonetaTheme.Typography.caption)
                            .foregroundColor(MonetaTheme.Colors.danger)
                    }
                }

                Section("Details") {
                    TextField("Description (e.g., Whole Foods Market)", text: $viewModel.title)
                        .accessibilityLabel("Transaction title")

                    if let titleError = viewModel.validationResult.titleError {
                        Text(titleError)
                            .font(MonetaTheme.Typography.caption)
                            .foregroundColor(MonetaTheme.Colors.danger)
                    }

                    Picker("Category", selection: $viewModel.category) {
                        ForEach(viewModel.availableCategories) { category in
                            Label(category.displayName, systemImage: category.systemImage)
                                .tag(category)
                        }
                    }

                    Picker("Account", selection: $viewModel.accountID) {
                        ForEach(store.accounts) { account in
                            Text("\(account.name) (••\(account.lastFourDigits))")
                                .tag(Optional(account.id))
                        }
                    }

                    if let accountError = viewModel.validationResult.accountError {
                        Text(accountError)
                            .font(MonetaTheme.Typography.caption)
                            .foregroundColor(MonetaTheme.Colors.danger)
                    }

                    DatePicker("Date", selection: $viewModel.date, displayedComponents: [.date])
                }

                Section("Note (Optional)") {
                    TextField("Add context or memo", text: $viewModel.note, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle(viewModel.isEditing ? "Edit Transaction" : "New Transaction")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if let validated = viewModel.buildValidatedTransaction() {
                            onSave(validated)
                            dismiss()
                        }
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}
