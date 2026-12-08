# Moneta

**Moneta** is a native iOS personal finance application built with **Swift**, **SwiftUI**, **MVVM**, and **Swift Charts**. Designed with an editorial, private-banking aesthetic, Moneta demonstrates production-grade iOS architecture, deterministic financial calculations, local atomic persistence, and accessible UI engineering.

> **Portfolio Showcase:** This project is built as an original demonstration of senior-level native iOS engineering for prospective freelance clients and technical reviewers.

---

## Features

### 1. Dashboard
- **Total Net Balance** computed dynamically across checking, savings, and credit accounts.
- **Monthly Cash Flow** summary comparing current-month income and expenses.
- **Account Cards** carousel displaying institution details, masked account numbers, and live balances.
- **7-Day Spending Chart** powered by Swift Charts.
- **Budget Health** preview highlighting approaching-limit and over-budget categories.
- **Recent Transactions** with tap-to-edit support.

### 2. Transactions
- Full ledger grouped chronologically (`Today`, `Yesterday`, formatted dates).
- **Real-time Search** across transaction title, category, and notes.
- **Multi-axis Filtering** by transaction type (`All`, `Expenses`, `Income`) and category chips.
- **Add & Edit Sheet** with structured form validation (`TransactionValidator`).
- **Swipe-to-Delete** with transient feedback banners.

### 3. Budgets
- Monthly category spending limits with animated progress bars.
- Semantic status indicators: **On Track**, **Near Limit** ($\ge 85\%$), and **Over Budget**.
- Remaining / over-budget calculations and over-budget summary alerts.
- Create, edit, and delete category budgets with validation.

### 4. Analytics
- **Weekly** (7-day daily spending bar chart) and **Monthly** (4-month grouped Income vs. Expenses bar chart) views.
- **Savings Rate** and monthly net cash flow card.
- **Category Breakdown** with Swift Charts `SectorMark` donut chart (iOS 17+) and horizontal `BarMark` fallback on iOS 16, paired with ranked percentage shares.

### 5. Settings & Workspace Isolation
- **Appearance:** System, Light, or Dark mode.
- **Currency:** USD, EUR, GBP, INR, CAD, AUD, JPY.
- **Strict Demo vs. Personal Isolation:** Switch between **Demo Portfolio** (in-memory realistic sample data) and **Personal Ledger** (persisted locally on device). Demo edits never overwrite personal data.

---

## Screenshots

| Dashboard | Transactions | Budgets | Analytics |
| :---: | :---: | :---: | :---: |
| ![Dashboard](docs/screenshots/dashboard.png) | ![Transactions](docs/screenshots/transactions.png) | ![Budgets](docs/screenshots/budgets.png) | ![Analytics](docs/screenshots/analytics.png) |

> See [docs/screenshots/README.md](docs/screenshots/README.md) for instructions on capturing and adding simulator screenshots.

---

## Tech Stack & Requirements

- **Language:** Swift 5
- **UI Framework:** SwiftUI
- **Charts:** Swift Charts
- **Architecture:** MVVM with Dependency Injection
- **Persistence:** Protocol-driven local atomic JSON (`FileManager` + `UserDefaults`), zero third-party dependencies
- **Minimum Deployment Target:** iOS 16.0+
- **Testing:** `XCTest` unit test suite (`MonetaTests`)

---

## Setup Instructions

1. Clone the repository:
   ```bash
   git clone https://github.com/<your-username>/Moneta.git
   cd Moneta
   ```
2. Open `Moneta.xcodeproj` in **Xcode 15 or newer**.
3. Select an iOS Simulator (e.g., **iPhone 16** or **iPhone 17 Pro**, iOS 16.0+).
4. Press `Cmd + R` to build and run, or `Cmd + U` to execute the unit test suite.

### Running Tests via CLI
```bash
xcodebuild test \
  -project Moneta.xcodeproj \
  -scheme Moneta \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

---

## Documentation

- [Architecture Overview](ARCHITECTURE.md) — MVVM layers, state management, persistence isolation, and design system.
- [Portfolio Summary](PORTFOLIO.md) — Client-facing overview of engineering decisions and capabilities demonstrated.
