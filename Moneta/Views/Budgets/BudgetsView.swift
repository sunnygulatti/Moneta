import SwiftUI

/// Monthly category budget management screen with progress tracking and over-budget alerts.
struct BudgetsView: View {
    @EnvironmentObject private var store: AppStore
    @StateObject private var viewModel = BudgetsViewModel()

    @State private var isPresentingAddBudget = false
    @State private var editingBudget: Budget?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: MonetaTheme.Spacing.lg) {
                    let progressItems = viewModel.budgetProgressList(in: store)

                    if progressItems.isEmpty {
                        EmptyStateCard(
                            systemImage: "chart.bar.doc.horizontal",
                            title: "No Budgets Configured",
                            subtitle: "Create monthly category limits to stay ahead of your spending.",
                            actionTitle: "Create Budget"
                        ) {
                            isPresentingAddBudget = true
                        }
                    } else {
                        summaryCard
                        budgetsList(progressItems)
                    }
                }
                .padding(.horizontal, MonetaTheme.Spacing.md)
                .padding(.vertical, MonetaTheme.Spacing.sm)
            }
            .background(MonetaTheme.Colors.background.ignoresSafeArea())
            .navigationTitle("Budgets")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        isPresentingAddBudget = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundColor(MonetaTheme.Colors.accent)
                    }
                    .disabled(viewModel.unbudgetedExpenseCategories(in: store).isEmpty)
                    .accessibilityLabel("Add budget")
                }
            }
            .sheet(isPresented: $isPresentingAddBudget) {
                BudgetFormSheet(
                    availableCategories: viewModel.unbudgetedExpenseCategories(in: store),
                    currency: store.currency
                ) { category, limit in
                    store.upsertBudget(category: category, monthlyLimit: limit)
                }
            }
            .sheet(item: $editingBudget) { budget in
                BudgetFormSheet(
                    editingBudget: budget,
                    availableCategories: [budget.category],
                    currency: store.currency,
                    onSave: { category, limit in
                        store.upsertBudget(category: category, monthlyLimit: limit)
                    },
                    onDelete: {
                        store.deleteBudget(id: budget.id)
                    }
                )
            }
        }
    }

    private var summaryCard: some View {
        let totalBudgeted = viewModel.totalBudgeted(in: store)
        let totalSpent = viewModel.totalSpentInBudgets(in: store)
        let remaining = viewModel.totalRemaining(in: store)
        let overCount = viewModel.overBudgetCount(in: store)

        return VStack(alignment: .leading, spacing: MonetaTheme.Spacing.md) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Monthly Budget Remaining")
                        .font(MonetaTheme.Typography.callout)
                        .foregroundColor(MonetaTheme.Colors.textSecondary)

                    Text(CurrencyFormatterService.format(remaining, currency: store.currency))
                        .font(MonetaTheme.Typography.heroAmount.monospacedDigit())
                        .foregroundColor(remaining < 0 ? MonetaTheme.Colors.danger : MonetaTheme.Colors.textPrimary)
                        .minimumScaleFactor(0.75)
                        .lineLimit(1)
                }

                Spacer()

                if overCount > 0 {
                    Label("\(overCount) Over", systemImage: "exclamationmark.triangle.fill")
                        .font(MonetaTheme.Typography.micro)
                        .foregroundColor(MonetaTheme.Colors.danger)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(MonetaTheme.Colors.danger.opacity(0.12))
                        .clipShape(Capsule())
                }
            }

            Divider()
                .overlay(MonetaTheme.Colors.border)

            HStack {
                metricColumn(
                    title: "Total Budgeted",
                    value: CurrencyFormatterService.format(totalBudgeted, currency: store.currency)
                )
                Spacer()
                metricColumn(
                    title: "Spent This Month",
                    value: CurrencyFormatterService.format(totalSpent, currency: store.currency),
                    alignment: .trailing
                )
            }
        }
        .monetaCard(padding: MonetaTheme.Spacing.lg, cornerRadius: MonetaTheme.Radius.lg)
    }

    private func metricColumn(
        title: String,
        value: String,
        alignment: HorizontalAlignment = .leading
    ) -> some View {
        VStack(alignment: alignment, spacing: 2) {
            Text(title)
                .font(MonetaTheme.Typography.caption)
                .foregroundColor(MonetaTheme.Colors.textSecondary)

            Text(value)
                .font(MonetaTheme.Typography.cardTitle.monospacedDigit())
                .foregroundColor(MonetaTheme.Colors.textPrimary)
        }
    }

    private func budgetsList(_ items: [BudgetProgress]) -> some View {
        VStack(spacing: MonetaTheme.Spacing.sm) {
            ForEach(items) { progress in
                Button {
                    editingBudget = progress.budget
                } label: {
                    BudgetProgressRowView(progress: progress, currency: store.currency)
                        .monetaCard()
                }
                .buttonStyle(.plain)
            }
        }
    }
}

/// Sheet for creating or updating a monthly category budget.
private struct BudgetFormSheet: View {
    @Environment(\.dismiss) private var dismiss

    let editingBudget: Budget?
    let availableCategories: [TransactionCategory]
    let currency: CurrencyCode
    let onSave: (TransactionCategory, Decimal) -> Void
    var onDelete: (() -> Void)? = nil

    @State private var selectedCategory: TransactionCategory
    @State private var limitText: String
    @State private var errorMessage: String?

    init(
        editingBudget: Budget? = nil,
        availableCategories: [TransactionCategory],
        currency: CurrencyCode,
        onSave: @escaping (TransactionCategory, Decimal) -> Void,
        onDelete: (() -> Void)? = nil
    ) {
        self.editingBudget = editingBudget
        self.availableCategories = availableCategories
        self.currency = currency
        self.onSave = onSave
        self.onDelete = onDelete

        _selectedCategory = State(initialValue: editingBudget?.category ?? availableCategories.first ?? .groceries)
        if let limit = editingBudget?.monthlyLimit {
            _limitText = State(initialValue: NSDecimalNumber(decimal: limit).stringValue)
        } else {
            _limitText = State(initialValue: "")
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Category") {
                    if editingBudget != nil {
                        Label(selectedCategory.displayName, systemImage: selectedCategory.systemImage)
                            .foregroundColor(MonetaTheme.Colors.textPrimary)
                    } else {
                        Picker("Category", selection: $selectedCategory) {
                            ForEach(availableCategories) { category in
                                Label(category.displayName, systemImage: category.systemImage)
                                    .tag(category)
                            }
                        }
                    }
                }

                Section("Monthly Limit") {
                    HStack(spacing: MonetaTheme.Spacing.xs) {
                        Text(currency.symbol)
                            .font(.title3.weight(.semibold))
                            .foregroundColor(MonetaTheme.Colors.textSecondary)

                        TextField("0.00", text: $limitText)
                            .font(.title3.weight(.semibold).monospacedDigit())
                            .keyboardType(.decimalPad)
                    }

                    if let errorMessage {
                        Text(errorMessage)
                            .font(MonetaTheme.Typography.caption)
                            .foregroundColor(MonetaTheme.Colors.danger)
                    }
                }

                if let onDelete {
                    Section {
                        Button("Delete Budget", role: .destructive) {
                            onDelete()
                            dismiss()
                        }
                    }
                }
            }
            .navigationTitle(editingBudget == nil ? "New Budget" : "Edit Budget")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let validation = TransactionValidator.validateBudgetLimit(limitText)
                        errorMessage = validation.error
                        if let parsed = validation.parsedLimit {
                            onSave(selectedCategory, parsed)
                            dismiss()
                        }
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}
