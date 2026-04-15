import Foundation

struct Formatters {
    static let currency: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = "₹"
        formatter.maximumFractionDigits = 0
        return formatter
    }()
    
    static func formatCurrency(_ value: Double) -> String {
        return currency.string(from: NSNumber(value: value)) ?? "₹\(Int(value))"
    }
}
