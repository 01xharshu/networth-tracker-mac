import Foundation
import SwiftData

@Model
final class Liability {
    var id: UUID = UUID()
    var name: String
    var bankName: String
    var principal: Double
    var interestRate: Double
    var tenureMonths: Int
    var emiAmount: Double
    var startDate: Date
    
    var currentBalance: Double
    var totalInterestPaid: Double = 0.0
    
    var lastUpdated: Date = Date()
    var notes: String = ""
    var tags: [String] = []
    
    init(name: String, bankName: String, principal: Double, interestRate: Double, tenureMonths: Int, emiAmount: Double, startDate: Date, currentBalance: Double? = nil) {
        self.name = name
        self.bankName = bankName
        self.principal = principal
        self.interestRate = interestRate
        self.tenureMonths = tenureMonths
        self.emiAmount = emiAmount
        self.startDate = startDate
        self.currentBalance = currentBalance ?? principal
    }
    
    func updateBalance() {
        self.currentBalance = Calculators.calculateRemainingBalance(
            principal: principal,
            annualRate: interestRate,
            tenureMonths: tenureMonths,
            startDate: startDate,
            currentDate: Date()
        )
        self.lastUpdated = Date()
    }
}
