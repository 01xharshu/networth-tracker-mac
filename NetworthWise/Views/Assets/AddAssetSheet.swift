import SwiftUI
import SwiftData

struct AddAssetSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var selectedCategory: AssetCategory = .stocks
    @State private var currentValue: Double = 0
    @State private var ticker = ""
    @State private var shares: Double = 0
    @State private var avgBuyPrice: Double = 0
    @State private var interestRate: Double = 0
    @State private var bankName = ""
    @State private var maturityDate = Date().addingTimeInterval(365*24*60*60)
    @State private var acquisitionDate = Date()
    @State private var notes = ""
    @State private var tagsString = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Basic Info") {
                    TextField("Asset Name", text: $name)
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(AssetCategory.allCases, id: \.self) { category in
                            Label(category.rawValue, systemImage: category.icon).tag(category)
                        }
                    }
                }
                
                Section("Financial Details") {
                    HStack {
                        Text("Current Value")
                        Spacer()
                        TextField("Amount", value: $currentValue, format: .currency(code: "INR"))
                            .multilineTextAlignment(.trailing)
                    }
                    
                    if selectedCategory == .stocks || selectedCategory == .mutualFunds {
                        TextField("Ticker/Symbol", text: $ticker)
                        HStack {
                            Text("Shares/Units")
                            Spacer()
                            TextField("Count", value: $shares, format: .number)
                                .multilineTextAlignment(.trailing)
                        }
                        HStack {
                            Text("Avg. Buy Price")
                            Spacer()
                            TextField("Price", value: $avgBuyPrice, format: .currency(code: "INR"))
                                .multilineTextAlignment(.trailing)
                        }
                    }
                    
                    if selectedCategory == .fixedDeposits || selectedCategory == .ppf || selectedCategory == .savings {
                        TextField("Bank/Institute", text: $bankName)
                        HStack {
                            Text("Interest Rate %")
                            Spacer()
                            TextField("Rate", value: $interestRate, format: .number)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 60)
                        }
                        
                        if selectedCategory == .fixedDeposits {
                            DatePicker("Maturity Date", selection: $maturityDate, displayedComponents: .date)
                        }
                    }
                    
                    DatePicker("Acquisition/Start Date", selection: $acquisitionDate, displayedComponents: .date)
                }
                
                Section("Additional Information") {
                    TextField("Tags (comma separated)", text: $tagsString)
                    TextField("Notes", text: $notes, axis: .vertical)
                        .lineLimit(3...5)
                }
            }
            .formStyle(.grouped)
            .navigationTitle("Add New Asset")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveAsset()
                    }
                    .disabled(name.isEmpty || currentValue <= 0)
                }
            }
        }
        .frame(width: 500, height: 600)
    }
    
    private func saveAsset() {
        let newAsset = Asset(
            name: name,
            type: selectedCategory.rawValue,
            icon: selectedCategory.icon,
            currentValue: currentValue,
            initialValue: (selectedCategory == .stocks || selectedCategory == .mutualFunds) ? (shares * avgBuyPrice) : currentValue,
            shares: (selectedCategory == .stocks || selectedCategory == .mutualFunds) ? shares : nil,
            avgBuyPrice: (selectedCategory == .stocks || selectedCategory == .mutualFunds) ? avgBuyPrice : nil,
            ticker: selectedCategory == .stocks ? ticker : nil,
            interestRate: (selectedCategory == .fixedDeposits || selectedCategory == .ppf || selectedCategory == .savings) ? interestRate : nil,
            maturityDate: selectedCategory == .fixedDeposits ? maturityDate : nil,
            bankName: bankName.isEmpty ? nil : bankName,
            notes: notes
        )
        newAsset.acquisitionDate = acquisitionDate
        newAsset.tags = tagsString.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        
        modelContext.insert(newAsset)
        dismiss()
    }
}
