import Foundation

/// Supported display currencies in Moneta.
enum CurrencyCode: String, CaseIterable, Codable, Identifiable {
    case usd = "USD"
    case eur = "EUR"
    case gbp = "GBP"
    case inr = "INR"
    case cad = "CAD"
    case aud = "AUD"
    case jpy = "JPY"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .usd, .cad, .aud: return "$"
        case .eur: return "€"
        case .gbp: return "£"
        case .inr: return "₹"
        case .jpy: return "¥"
        }
    }

    var displayName: String {
        switch self {
        case .usd: return "US Dollar (USD)"
        case .eur: return "Euro (EUR)"
        case .gbp: return "British Pound (GBP)"
        case .inr: return "Indian Rupee (INR)"
        case .cad: return "Canadian Dollar (CAD)"
        case .aud: return "Australian Dollar (AUD)"
        case .jpy: return "Japanese Yen (JPY)"
        }
    }

    var fractionDigits: Int {
        self == .jpy ? 0 : 2
    }
}

/// Thread-safe currency and date formatting utilities.
enum CurrencyFormatterService {
    static func format(
        _ amount: Decimal,
        currency: CurrencyCode,
        showSign: Bool = false
    ) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency.rawValue
        formatter.currencySymbol = currency.symbol
        formatter.maximumFractionDigits = currency.fractionDigits
        formatter.minimumFractionDigits = currency.fractionDigits

        let nsAmount = NSDecimalNumber(decimal: abs(amount))
        let formatted = formatter.string(from: nsAmount) ?? "\(currency.symbol)0.00"

        if amount < 0 {
            return "-\(formatted)"
        } else if showSign && amount > 0 {
            return "+\(formatted)"
        }
        return formatted
    }

    static func formatCompact(_ amount: Decimal, currency: CurrencyCode) -> String {
        let doubleValue = NSDecimalNumber(decimal: amount).doubleValue
        let absValue = abs(doubleValue)
        let prefix = doubleValue < 0 ? "-" : ""

        if absValue >= 1_000_000 {
            return String(format: "%@%@%.1fM", prefix, currency.symbol, absValue / 1_000_000)
        } else if absValue >= 1_000 {
            return String(format: "%@%@%.1fK", prefix, currency.symbol, absValue / 1_000)
        }
        return format(amount, currency: currency)
    }
}
