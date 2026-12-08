import SwiftUI

/// Full transaction ledger with search, type filter, category chips,
/// grouped date sections, swipe-to-delete, and add/edit sheets.
struct TransactionsView: View {
    @EnvironmentObject private var store: AppStore
    @StateObject private var viewModel = TransactionsViewModel()

    @State private var isPresentingAdd = false
    @State private var editingTransaction: Transaction?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                filterBar

                let sections = viewModel.groupedSections(from: store.transactions)
                if sections.isEmpty {
                    ScrollView {
                        emptyStateView
                            .padding(MonetaTheme.Spacing.md)
                    }
                    .background(MonetaTheme.Colors.background)
                } else {
                    List {
                        ForEach(sections) { section in
                            Section {
                                ForEach(section.transactions) { transaction in
                                    Button {
                                        editingTransaction = transaction
                                    } label: {
                                        TransactionRowView(
                                            transaction: transaction,
                                            accountName: store.account(for: transaction.accountID)?.name,
                                            currency: store.currency
                                        )
                                    }
                                    .buttonStyle(.plain)
                                    .listRowBackground(MonetaTheme.Colors.surface)
                                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                        Button(role: .destructive) {
                                            withAnimation {
                                                store.deleteTransaction(id: transaction.id)
                                            }
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                                }
                            } header: {
                                Text(section.title)
                                    .font(MonetaTheme.Typography.caption.weight(.semibold))
                                    .foregroundColor(MonetaTheme.Colors.textSecondary)
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                    .scrollContentBackground(.hidden)
                    .background(MonetaTheme.Colors.background)
                }
            }
            .background(MonetaTheme.Colors.background.ignoresSafeArea())
            .navigationTitle("Transactions")
            .searchable(
                text: $viewModel.searchText,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "Search title, category, or note"
            )
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        isPresentingAdd = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundColor(MonetaTheme.Colors.accent)
                    }
                    .accessibilityLabel("Add transaction")
                }
            }
            .sheet(isPresented: $isPresentingAdd) {
                TransactionFormView(defaultAccountID: store.accounts.first?.id) { newTx in
                    store.addTransaction(newTx)
                }
            }
            .sheet(item: $editingTransaction) { transaction in
                TransactionFormView(
                    transaction: transaction,
                    defaultAccountID: store.accounts.first?.id
                ) { updatedTx in
                    store.updateTransaction(updatedTx)
                }
            }
        }
    }

    private var filterBar: some View {
        VStack(spacing: MonetaTheme.Spacing.xs) {
            Picker("Transaction Type", selection: $viewModel.selectedType) {
                ForEach(TransactionTypeFilter.allCases) { filter in
                    Text(filter.title).tag(filter)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, MonetaTheme.Spacing.md)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: MonetaTheme.Spacing.xs) {
                    categoryChip(title: "All Categories", isSelected: viewModel.selectedCategory == nil) {
                        viewModel.selectedCategory = nil
                    }

                    ForEach(TransactionCategory.allCases) { category in
                        categoryChip(
                            title: category.displayName,
                            isSelected: viewModel.selectedCategory == category
                        ) {
                            viewModel.selectedCategory = (viewModel.selectedCategory == category) ? nil : category
                        }
                    }
                }
                .padding(.horizontal, MonetaTheme.Spacing.md)
            }
        }
        .padding(.vertical, MonetaTheme.Spacing.xs)
        .background(MonetaTheme.Colors.background)
    }

    private func categoryChip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(MonetaTheme.Typography.caption.weight(.medium))
                .foregroundColor(isSelected ? .white : MonetaTheme.Colors.textSecondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? MonetaTheme.Colors.accent : MonetaTheme.Colors.surface)
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .strokeBorder(isSelected ? Color.clear : MonetaTheme.Colors.border, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var emptyStateView: some View {
        if viewModel.hasActiveFilters {
            EmptyStateCard(
                systemImage: "line.3.horizontal.decrease.circle",
                title: "No Matching Transactions",
                subtitle: "Try adjusting your search query or clearing active filters.",
                actionTitle: "Clear Filters"
            ) {
                viewModel.clearFilters()
            }
        } else {
            EmptyStateCard(
                systemImage: "arrow.left.arrow.right.circle",
                title: "No Transactions Yet",
                subtitle: "Add your first income or expense to start tracking cash flow.",
                actionTitle: "Add Transaction"
            ) {
                isPresentingAdd = true
            }
        }
    }
}
