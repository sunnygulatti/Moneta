# Portfolio Case Study: Moneta

## Project Overview
**Moneta** is a native iOS personal finance application designed and engineered to demonstrate commercial-grade iOS product development. Rather than a static UI prototype, Moneta is a complete, testable application featuring real financial calculations, local persistence, form validation, adaptive Light/Dark theming, and native Swift Charts visualizations.

## Engineering Highlights
- **Clean MVVM Architecture:** Clear separation between domain models, pure calculation services, `@MainActor` ViewModels, and small, reusable SwiftUI views.
- **Deterministic Financial Logic:** `Decimal`-based currency arithmetic (avoiding floating-point rounding bugs) covered by `XCTest` unit tests for balances, monthly scoping, budget thresholds, and chart series.
- **Data Integrity & Workspace Separation:** Protocol-driven persistence (`FinancePersistenceProtocol`) with atomic file writes and strict isolation between demonstration data and user-entered personal records.
- **Refined Visual Craft:** Custom `MonetaTheme` design system featuring semantic colors, hairline card borders, Dynamic Type support, and iOS 16+ Swift Charts compatibility (with `SectorMark` on iOS 17+ and a clean `BarMark` fallback on iOS 16).
- **Accessible & Resilient UX:** Handles loading, empty, error, and transient success states cleanly, with VoiceOver labels across cards, rows, and budget progress indicators.
