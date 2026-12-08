# Architecture Documentation

Moneta is structured around a clean **MVVM (Model-View-ViewModel)** architecture with protocol-oriented dependency injection and pure domain services.

---

## Directory Structure

```text
Moneta/
├── App/
│   ├── MonetaApp.swift              # App entry point & AppStore injection
│   └── MainTabView.swift            # Root 5-tab navigation & toast banner host
├── Core/
│   ├── DesignSystem/
│   │   └── MonetaTheme.swift        # Semantic colors, typography, spacing, card modifiers
│   ├── Persistence/
│   │   └── FinancePersistenceService.swift  # Protocol + FileManager atomic JSON + InMemory store
│   └── Services/
│       ├── CurrencyFormatterService.swift   # Locale-aware currency & compact formatting
│       ├── FinancialCalculator.swift        # Pure financial & chart aggregation engine
│       └── TransactionValidator.swift       # Form input validation
├── Models/
│   ├── AccountModels.swift          # Account & AccountType
│   ├── AppPreferences.swift         # Appearance, CurrencyCode, DataMode
│   ├── BudgetModels.swift           # Budget, BudgetStatus, BudgetProgress
│   ├── DemoDataProvider.swift       # Curated, isolated demonstration snapshot
│   └── TransactionModels.swift      # Transaction, TransactionCategory, TransactionType
├── ViewModels/
│   ├── AppStore.swift               # Central @MainActor workspace coordinator
│   ├── AnalyticsViewModel.swift
│   ├── BudgetsViewModel.swift
│   ├── DashboardViewModel.swift
│   ├── TransactionFormViewModel.swift
│   └── TransactionsViewModel.swift
└── Views/
    ├── Components/                  # Reusable cards, badges, rows, empty/toast states
    ├── Dashboard/
    ├── Transactions/
    ├── Budgets/
    ├── Analytics/
    └── Settings/
```

---

## Key Architectural Decisions

### 1. Pure Financial Calculation Engine (`FinancialCalculator`)
All balances, monthly totals, budget utilization ratios, and chart series are computed in a stateless enum (`FinancialCalculator`) with explicit `Calendar` and `Date` parameters. This eliminates side effects and makes financial logic 100% deterministic and unit-testable.

### 2. Strict Demo vs. Personal Data Isolation
`AppStore` manages two mutually exclusive modes via `DataMode`:
- **Demo Portfolio (`DataMode.demo`):** Hydrated from `DemoDataProvider.makeSnapshot()` in memory. Users can freely add, edit, or delete records to test the UI, and restore defaults at any time without touching disk.
- **Personal Ledger (`DataMode.personal`):** Persisted atomically to `Application Support/Moneta/personal_ledger.json` using `.atomic` and `.completeFileProtection` write options via `FinancePersistenceProtocol`.

### 3. Protocol-Oriented Persistence & Dependency Injection
`AppStore` accepts `FinancePersistenceProtocol` in its initializer:
- Production uses `FileFinancePersistenceService`.
- Unit tests and SwiftUI Previews use `InMemoryFinancePersistenceService` (or `FileFinancePersistenceService` pointed at a temporary directory).

### 4. Design System & Accessibility
`MonetaTheme` centralizes adaptive Light/Dark `UIColor` definitions, spacing tokens, corner radii, and Dynamic Type–compatible typography with `.monospacedDigit()` on all monetary figures. Views include semantic accessibility labels and values for VoiceOver.

### 5. Zero Third-Party Dependencies
Every feature—including charts (`Swift Charts`), persistence (`Foundation`), and UI (`SwiftUI`)—is built exclusively with Apple's native SDKs, ensuring long-term maintainability and fast build times.
