import Charts
import SwiftUI

/// Financial analytics screen featuring weekly/monthly trends,
/// income vs. expenses comparison, and category breakdowns.
struct AnalyticsView: View {
    @EnvironmentObject private var store: AppStore
    @StateObject private var viewModel = AnalyticsViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: MonetaTheme.Spacing.lg) {
                    Picker("Timeframe", selection: $viewModel.timeframe) {
                        ForEach(AnalyticsTimeframe.allCases) { option in
                            Text(option.title).tag(option)
                        }
                    }
                    .pickerStyle(.segmented)

                    if store.transactions.isEmpty {
                        EmptyStateCard(
                            systemImage: "chart.xyaxis.line",
                            title: "No Analytics Available",
                            subtitle: "Record transactions to unlock spending trends and category breakdowns."
                        )
                    } else {
                        cashFlowSummaryCard
                        primaryTrendChartCard
                        categoryBreakdownCard
                    }
                }
                .padding(.horizontal, MonetaTheme.Spacing.md)
                .padding(.vertical, MonetaTheme.Spacing.sm)
            }
            .background(MonetaTheme.Colors.background.ignoresSafeArea())
            .navigationTitle("Analytics")
        }
    }

    private var cashFlowSummaryCard: some View {
        let income = viewModel.totalIncome(in: store)
        let expenses = viewModel.totalExpenses(in: store)
        let savingsRate = viewModel.savingsRate(in: store)

        return HStack(spacing: MonetaTheme.Spacing.md) {
            VStack(alignment: .leading, spacing: 4) {
                Text("This Month's Cash Flow")
                    .font(MonetaTheme.Typography.caption)
                    .foregroundColor(MonetaTheme.Colors.textSecondary)

                Text(CurrencyFormatterService.format(income - expenses, currency: store.currency, showSign: true))
                    .font(MonetaTheme.Typography.pageTitle.monospacedDigit())
                    .foregroundColor(income >= expenses ? MonetaTheme.Colors.income : MonetaTheme.Colors.expense)

                Text("Savings rate: \(Int((savingsRate * 100).rounded()))%")
                    .font(MonetaTheme.Typography.caption.weight(.medium))
                    .foregroundColor(MonetaTheme.Colors.textSecondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 6) {
                HStack(spacing: 6) {
                    Circle().fill(MonetaTheme.Colors.income).frame(width: 8, height: 8)
                    Text(CurrencyFormatterService.formatCompact(income, currency: store.currency))
                        .font(MonetaTheme.Typography.caption.weight(.semibold).monospacedDigit())
                }
                HStack(spacing: 6) {
                    Circle().fill(MonetaTheme.Colors.expense).frame(width: 8, height: 8)
                    Text(CurrencyFormatterService.formatCompact(expenses, currency: store.currency))
                        .font(MonetaTheme.Typography.caption.weight(.semibold).monospacedDigit())
                }
            }
        }
        .monetaCard()
    }

    @ViewBuilder
    private var primaryTrendChartCard: some View {
        if viewModel.timeframe == .weekly {
            weeklyChartCard
        } else {
            monthlyCashFlowChartCard
        }
    }

    private var weeklyChartCard: some View {
        let points = viewModel.weeklySpending(in: store)

        return VStack(alignment: .leading, spacing: MonetaTheme.Spacing.sm) {
            Text("Weekly Spending")
                .font(MonetaTheme.Typography.sectionTitle)
                .foregroundColor(MonetaTheme.Colors.textPrimary)

            Chart(points) { point in
                BarMark(
                    x: .value("Day", point.label),
                    y: .value("Amount", NSDecimalNumber(decimal: point.total).doubleValue)
                )
                .foregroundStyle(MonetaTheme.Colors.accent)
                .cornerRadius(6)
            }
            .chartYAxis {
                AxisMarks(position: .leading) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [3]))
                        .foregroundStyle(MonetaTheme.Colors.border)
                    AxisValueLabel {
                        if let amount = value.as(Double.self) {
                            Text(CurrencyFormatterService.formatCompact(Decimal(amount), currency: store.currency))
                                .font(MonetaTheme.Typography.caption)
                        }
                    }
                }
            }
            .frame(height: 200)
        }
        .monetaCard()
    }

    private var monthlyCashFlowChartCard: some View {
        let points = viewModel.monthlyCashFlow(in: store)

        return VStack(alignment: .leading, spacing: MonetaTheme.Spacing.sm) {
            HStack {
                Text("Income vs. Expenses")
                    .font(MonetaTheme.Typography.sectionTitle)
                    .foregroundColor(MonetaTheme.Colors.textPrimary)

                Spacer()

                HStack(spacing: MonetaTheme.Spacing.sm) {
                    legendDot(label: "Income", color: MonetaTheme.Colors.income)
                    legendDot(label: "Expense", color: MonetaTheme.Colors.expense)
                }
            }

            Chart {
                ForEach(points) { point in
                    BarMark(
                        x: .value("Month", point.label),
                        y: .value("Amount", NSDecimalNumber(decimal: point.income).doubleValue)
                    )
                    .position(by: .value("Type", "Income"))
                    .foregroundStyle(MonetaTheme.Colors.income)
                    .cornerRadius(4)

                    BarMark(
                        x: .value("Month", point.label),
                        y: .value("Amount", NSDecimalNumber(decimal: point.expense).doubleValue)
                    )
                    .position(by: .value("Type", "Expense"))
                    .foregroundStyle(MonetaTheme.Colors.expense)
                    .cornerRadius(4)
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [3]))
                        .foregroundStyle(MonetaTheme.Colors.border)
                    AxisValueLabel {
                        if let amount = value.as(Double.self) {
                            Text(CurrencyFormatterService.formatCompact(Decimal(amount), currency: store.currency))
                                .font(MonetaTheme.Typography.caption)
                        }
                    }
                }
            }
            .frame(height: 210)
        }
        .monetaCard()
    }

    private func legendDot(label: String, color: Color) -> some View {
        HStack(spacing: 4) {
            Circle()
                .fill(color)
                .frame(width: 7, height: 7)
            Text(label)
                .font(MonetaTheme.Typography.caption)
                .foregroundColor(MonetaTheme.Colors.textSecondary)
        }
    }

    private var categoryBreakdownCard: some View {
        let items = viewModel.categoryBreakdown(in: store)

        return VStack(alignment: .leading, spacing: MonetaTheme.Spacing.md) {
            Text(viewModel.timeframe == .monthly ? "Monthly Category Breakdown" : "All-Time Category Breakdown")
                .font(MonetaTheme.Typography.sectionTitle)
                .foregroundColor(MonetaTheme.Colors.textPrimary)

            if items.isEmpty {
                Text("No expense categories recorded for this period.")
                    .font(MonetaTheme.Typography.callout)
                    .foregroundColor(MonetaTheme.Colors.textSecondary)
                    .padding(.vertical, MonetaTheme.Spacing.md)
            } else {
                categoryChart(items: items)

                VStack(spacing: MonetaTheme.Spacing.sm) {
                    ForEach(items) { item in
                        HStack(spacing: MonetaTheme.Spacing.sm) {
                            CategoryBadgeView(category: item.category, size: 32)

                            Text(item.category.displayName)
                                .font(MonetaTheme.Typography.cardTitle)
                                .foregroundColor(MonetaTheme.Colors.textPrimary)

                            Spacer()

                            Text("\(Int((item.share * 100).rounded()))%")
                                .font(MonetaTheme.Typography.caption.monospacedDigit())
                                .foregroundColor(MonetaTheme.Colors.textSecondary)

                            Text(CurrencyFormatterService.format(item.total, currency: store.currency))
                                .font(MonetaTheme.Typography.cardTitle.monospacedDigit())
                                .foregroundColor(MonetaTheme.Colors.textPrimary)
                                .frame(minWidth: 80, alignment: .trailing)
                        }
                    }
                }
            }
        }
        .monetaCard()
    }

    @ViewBuilder
    private func categoryChart(items: [CategorySpendItem]) -> some View {
        if #available(iOS 17.0, *) {
            Chart(items) { item in
                SectorMark(
                    angle: .value("Spend", NSDecimalNumber(decimal: item.total).doubleValue),
                    innerRadius: .ratio(0.62),
                    angularInset: 1.5
                )
                .cornerRadius(4)
                .foregroundStyle(item.category.tintColor)
            }
            .frame(height: 190)
        } else {
            Chart(items.prefix(6)) { item in
                BarMark(
                    x: .value("Spend", NSDecimalNumber(decimal: item.total).doubleValue),
                    y: .value("Category", item.category.displayName)
                )
                .foregroundStyle(item.category.tintColor)
                .cornerRadius(4)
            }
            .frame(height: 190)
        }
    }
}
