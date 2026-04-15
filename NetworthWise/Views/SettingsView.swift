import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query var assets: [Asset]
    @Query var liabilities: [Liability]
    @Query var scores: [CreditScoreEntry]
    
    @AppStorage("currencyCode") private var currencyCode = "INR"
    @AppStorage("userName") private var userName = "Harsh"
    
    var body: some View {
        Form {
            Section("Profile") {
                TextField("Name", text: $userName)
                Picker("Currency", selection: $currencyCode) {
                    Text("INR (₹)").tag("INR")
                    Text("USD ($)").tag("USD")
                    Text("EUR (€)").tag("EUR")
                    Text("GBP (£)").tag("GBP")
                }
            }
            
            Section("Data Management") {
                Button(action: seedSampleData) {
                    Label("Seed Sample Data", systemImage: "plus.square.on.square")
                }
                
                Button(action: exportData) {
                    Label("Export Data (JSON)", systemImage: "square.and.arrow.up")
                }
                
                Button(action: importData) {
                    Label("Import Data", systemImage: "square.and.arrow.down")
                }
                
                Button(role: .destructive, action: clearAllData) {
                    Label("Clear All Data", systemImage: "trash")
                }
            }
            
            Section("About") {
                HStack {
                    Text("Version")
                    Spacer()
                    Text("1.0.0")
                        .foregroundStyle(.secondary)
                }
                Text("NetworthWise - Premium Financial Tracking")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .padding()
    }
    
    private func exportData() {
        // Implementation for export would go here
        // In a real app, we'd use FilePicker or SavePanel
        print("Exporting data...")
    }
    
    private func importData() {
        // Implementation for import would go here
        print("Importing data...")
    }
    
    private func clearAllData() {
        do {
            try modelContext.delete(model: Asset.self)
            try modelContext.delete(model: Liability.self)
            try modelContext.delete(model: CreditScoreEntry.self)
            try modelContext.delete(model: NetWorthHistory.self)
        } catch {
            print("Failed to clear data: \(error)")
        }
    }
    
    private func seedSampleData() {
        // Clear first
        clearAllData()
        
        // Assets
        let stocks = Asset(name: "Apple Inc.", type: AssetCategory.stocks.rawValue, icon: AssetCategory.stocks.icon, currentValue: 150000, initialValue: 120000, shares: 10, avgBuyPrice: 12000, ticker: "AAPL")
        let mf = Asset(name: "HDFC Index Fund", type: AssetCategory.mutualFunds.rawValue, icon: AssetCategory.mutualFunds.icon, currentValue: 450000, initialValue: 400000, shares: 2500, avgBuyPrice: 160)
        let fd = Asset(name: "ICICI Bank FD", type: AssetCategory.fixedDeposits.rawValue, icon: AssetCategory.fixedDeposits.icon, currentValue: 1000000, initialValue: 1000000, interestRate: 7.5, bankName: "ICICI")
        let savings = Asset(name: "Primary Savings", type: AssetCategory.savings.rawValue, icon: AssetCategory.savings.icon, currentValue: 250000, initialValue: 250000, interestRate: 3.5, bankName: "HDFC")
        
        modelContext.insert(stocks)
        modelContext.insert(mf)
        modelContext.insert(fd)
        modelContext.insert(savings)
        
        // Liabilities
        let homeLoan = Liability(name: "Home Loan", bankName: "SBI", principal: 5000000, interestRate: 8.5, tenureMonths: 240, emiAmount: 45000, startDate: Date().addingTimeInterval(-86400*365), currentBalance: 4800000)
        let carLoan = Liability(name: "Car Loan", bankName: "HDFC", principal: 1200000, interestRate: 9.0, tenureMonths: 60, emiAmount: 25000, startDate: Date().addingTimeInterval(-86400*30*6), currentBalance: 1050000)
        
        modelContext.insert(homeLoan)
        modelContext.insert(carLoan)
        
        // Credit Scores
        let s1 = CreditScoreEntry(date: Date().addingTimeInterval(-86400*90), cibil: 740, crif: 730, experian: 750)
        let s2 = CreditScoreEntry(date: Date().addingTimeInterval(-86400*60), cibil: 755, crif: 745, experian: 760)
        let s3 = CreditScoreEntry(date: Date().addingTimeInterval(-86400*30), cibil: 780, crif: 770, experian: 790)
        
        modelContext.insert(s1)
        modelContext.insert(s2)
        modelContext.insert(s3)
        
        // History
        let h1 = NetWorthHistory(date: Date().addingTimeInterval(-86400*30), totalAssets: 1800000, totalLiabilities: 6000000)
        let h2 = NetWorthHistory(date: Date(), totalAssets: 1850000, totalLiabilities: 5850000)
        
        modelContext.insert(h1)
        modelContext.insert(h2)
    }
}
