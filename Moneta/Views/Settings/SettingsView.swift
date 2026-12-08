import SwiftUI

/// Settings screen for appearance, currency, workspace mode (Demo vs Personal),
/// data management, and portfolio project information.
struct SettingsView: View {
    @EnvironmentObject private var store: AppStore
    @State private var isConfirmingClearPersonal = false

    private var appVersionString: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Appearance") {
                    Picker("Theme", selection: $store.preferences.appearance) {
                        ForEach(AppearancePreference.allCases) { option in
                            Text(option.title).tag(option)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Currency") {
                    Picker("Display Currency", selection: $store.preferences.currency) {
                        ForEach(CurrencyCode.allCases) { code in
                            Text(code.displayName).tag(code)
                        }
                    }
                }

                Section {
                    Picker("Workspace", selection: Binding(
                        get: { store.dataMode },
                        set: { store.switchDataMode(to: $0) }
                    )) {
                        ForEach(DataMode.allCases) { mode in
                            Text(mode.title).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)

                    Text(store.dataMode.subtitle)
                        .font(MonetaTheme.Typography.caption)
                        .foregroundColor(MonetaTheme.Colors.textSecondary)
                } header: {
                    Text("Data Workspace")
                } footer: {
                    Text("Demo Portfolio data is isolated in memory and never overwrites your Personal Ledger.")
                }

                Section("Data Management") {
                    if store.dataMode == .demo {
                        Button("Restore Demo Sample Data") {
                            store.resetDemoData()
                        }
                    }

                    Button("Clear Personal Ledger Data", role: .destructive) {
                        isConfirmingClearPersonal = true
                    }
                }

                Section("About Moneta") {
                    LabeledContent("Version", value: appVersionString)
                    LabeledContent("Architecture", value: "SwiftUI + MVVM")
                    LabeledContent("Charts", value: "Swift Charts")
                    LabeledContent("Persistence", value: "Local Atomic JSON")

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Portfolio Showcase")
                            .font(MonetaTheme.Typography.cardTitle)
                        Text("Moneta is a native iOS personal finance application built to demonstrate production-grade SwiftUI engineering, clean MVVM separation, financial calculation accuracy, and accessible UI design.")
                            .font(MonetaTheme.Typography.caption)
                            .foregroundColor(MonetaTheme.Colors.textSecondary)
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Settings")
            .confirmationDialog(
                "Clear all personal transactions and budgets?",
                isPresented: $isConfirmingClearPersonal,
                titleVisibility: .visible
            ) {
                Button("Clear Personal Data", role: .destructive) {
                    store.clearPersonalData()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This removes your saved personal ledger from this device. Demo Portfolio data is unaffected.")
            }
        }
    }
}
