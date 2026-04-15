import Foundation
import SwiftData

@Model
final class Asset {
    var id: UUID = UUID()
    var name: String
    var type: String // Stocks, Mutual Funds, FDs, PPF, Emergency Fund, Salary, Other
    var icon: String
    var acquisitionDate: Date = Date()
    
    // Core values
    var currentValue: Double
    var initialValue: Double
    
    // Specific fields for different types
    var shares: Double? // For Stocks/MFs
    var avgBuyPrice: Double? // For Stocks/MFs
    var ticker: String? // For Stocks
    
    var interestRate: Double? // For FDs/Savings/PPF
    var maturityDate: Date? // For FDs
    var bankName: String?
    
    var lastUpdated: Date = Date()
    var notes: String = ""
    var tags: [String] = []
    
    init(name: String, type: String, icon: String, currentValue: Double, initialValue: Double, shares: Double? = nil, avgBuyPrice: Double? = nil, ticker: String? = nil, interestRate: Double? = nil, maturityDate: Date? = nil, bankName: String? = nil, notes: String = "", tags: [String] = []) {
        self.name = name
        self.type = type
        self.icon = icon
        self.currentValue = currentValue
        self.initialValue = initialValue
        self.shares = shares
        self.avgBuyPrice = avgBuyPrice
        self.ticker = ticker
        self.interestRate = interestRate
        self.maturityDate = maturityDate
        self.bankName = bankName
        self.notes = notes
        self.tags = tags
    }
    
    func updateCurrentValue() {
        if type == AssetCategory.fixedDeposits.rawValue, let interest = interestRate {
            self.currentValue = Calculators.calculateFDValue(
                principal: initialValue,
                annualRate: interest,
                startDate: acquisitionDate,
                currentDate: Date()
            )
            self.lastUpdated = Date()
        }
    }
}

enum AssetCategory: String, CaseIterable, Codable {
    case stocks = "Stocks"
    case mutualFunds = "Mutual Funds"
    case fixedDeposits = "FDs"
    case ppf = "PPF/EPF"
    case emergencyFund = "Emergency Fund"
    case savings = "Savings"
    case realEstate = "Real Estate"
    case crypto = "Crypto"
    case other = "Other"
    
    var icon: String {
        switch self {
        case .stocks: return "chart.line.uptrend.xyaxis"
        case .mutualFunds: return "chart.pie.fill"
        case .fixedDeposits: return "lock.fill"
        case .ppf: return "building.columns.fill"
        case .emergencyFund: return "bolt.shield.fill"
        case .savings: return "banknote.fill"
        case .realEstate: return "house.fill"
        case .crypto: return "bitcoinsign.circle.fill"
        case .other: return "ellipsis.circle.fill"
        }
    }
}
