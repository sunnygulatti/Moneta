import Foundation
import SwiftUI

/// User-selected appearance mode.
enum AppearancePreference: String, CaseIterable, Codable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: return "System"
        case .light: return "Light"
        case .dark: return "Dark"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

/// Clearly separates curated demonstration data from personal user-created data.
enum DataMode: String, CaseIterable, Codable, Identifiable {
    case demo
    case personal

    var id: String { rawValue }

    var title: String {
        switch self {
        case .demo: return "Demo Portfolio"
        case .personal: return "Personal Ledger"
        }
    }

    var subtitle: String {
        switch self {
        case .demo:
            return "Preloaded realistic sample data for exploring charts and budgets."
        case .personal:
            return "Your private, locally persisted accounts, budgets, and transactions."
        }
    }
}

/// Persisted application preferences.
struct AppPreferences: Codable, Equatable {
    var appearance: AppearancePreference = .system
    var currency: CurrencyCode = .usd
    var dataMode: DataMode = .demo
}
