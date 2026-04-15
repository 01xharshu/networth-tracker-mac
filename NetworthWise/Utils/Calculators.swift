import Foundation

struct Calculators {
    /// Calculate Compound Interest for FDs
    /// A = P(1 + r/n)^(nt)
    /// For simplicity, assuming quarterly compounding (n=4) as is common in many banks
    static func calculateFDValue(principal: Double, annualRate: Double, startDate: Date, currentDate: Date = Date()) -> Double {
        let n: Double = 4.0 // Quarterly
        let r = annualRate / 100.0
        
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: startDate, to: currentDate)
        let totalDays = Double(components.day ?? 0)
        let t = totalDays / 365.0
        
        if t <= 0 { return principal }
        
        let amount = principal * pow((1 + r/n), (n * t))
        return amount
    }
    
    /// Calculate Remaining Loan Balance
    /// This is a simplified version of an amortization schedule
    static func calculateRemainingBalance(principal: Double, annualRate: Double, tenureMonths: Int, startDate: Date, currentDate: Date = Date()) -> Double {
        let monthlyRate = (annualRate / 100.0) / 12.0
        let calendar = Calendar.current
        let components = calendar.dateComponents([.month], from: startDate, to: currentDate)
        let monthsPassed = components.month ?? 0
        
        if monthsPassed <= 0 { return principal }
        if monthsPassed >= tenureMonths || tenureMonths <= 0 { return 0 }
        
        // EMI Formula: P * r * (1 + r)^n / ((1 + r)^n - 1)
        if monthlyRate == 0 {
            let emi = principal / Double(tenureMonths)
            return max(0, principal - (emi * Double(monthsPassed)))
        }
        
        let powTerm = pow(1 + monthlyRate, Double(tenureMonths))
        let emi = principal * monthlyRate * powTerm / (powTerm - 1)
        
        var balance = principal
        for _ in 0..<monthsPassed {
            let interestForMonth = balance * monthlyRate
            let principalRepayment = emi - interestForMonth
            balance -= principalRepayment
        }
        
        return max(0, balance)
    }
}
