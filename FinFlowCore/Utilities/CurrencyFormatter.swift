import Foundation

public final class CurrencyFormatter: @unchecked Sendable {
    public static let shared = CurrencyFormatter()

    private let formatter: NumberFormatter

    private init() {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "INR"
        formatter.currencySymbol = "₹"
        formatter.maximumFractionDigits = 0
        self.formatter = formatter
    }

    public func string(from decimal: Decimal) -> String {
        formatter.string(from: decimal as NSDecimalNumber) ?? "₹0"
    }

    public func string(from double: Double) -> String {
        string(from: Decimal(double))
    }

    public func updateCurrency(code: String, symbol: String) {
        formatter.currencyCode = code
        formatter.currencySymbol = symbol
    }
}

public enum DateFormatters {
    public static let shortDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()

    public static let monthYear: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter
    }()
}
