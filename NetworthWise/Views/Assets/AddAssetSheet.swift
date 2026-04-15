import SwiftUI
import SwiftData

struct AddAssetSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    var editingAsset: Asset?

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

    private var isEditing: Bool { editingAsset != nil }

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
            .navigationTitle(isEditing ? "Edit Asset" : "Add New Asset")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(isEditing ? "Update" : "Save") {
                        if isEditing {
                            updateAsset()
                        } else {
                            saveAsset()
                        }
                    }
                    .disabled(name.isEmpty || currentValue <= 0)
                }
            }
            .onAppear {
                if let asset = editingAsset {
                    populateFields(from: asset)
                }
            }
        }
        .frame(width: 500, height: 600)
    }

    private func populateFields(from asset: Asset) {
        name = asset.name
        selectedCategory = AssetCategory(rawValue: asset.type) ?? .other
        currentValue = asset.currentValue
        ticker = asset.ticker ?? ""
        shares = asset.shares ?? 0
        avgBuyPrice = asset.avgBuyPrice ?? 0
        interestRate = asset.interestRate ?? 0
        bankName = asset.bankName ?? ""
        maturityDate = asset.maturityDate ?? Date().addingTimeInterval(365*24*60*60)
        acquisitionDate = asset.acquisitionDate
        notes = asset.notes
        tagsString = asset.tags.joined(separator: ", ")
    }

    private func updateAsset() {
        guard let asset = editingAsset else { return }
        asset.name = name
        asset.type = selectedCategory.rawValue
        asset.icon = selectedCategory.icon
        asset.currentValue = currentValue
        asset.initialValue = (selectedCategory == .stocks || selectedCategory == .mutualFunds) ? (shares * avgBuyPrice) : currentValue
        asset.shares = (selectedCategory == .stocks || selectedCategory == .mutualFunds) ? shares : nil
        asset.avgBuyPrice = (selectedCategory == .stocks || selectedCategory == .mutualFunds) ? avgBuyPrice : nil
        asset.ticker = selectedCategory == .stocks ? ticker : nil
        asset.interestRate = (selectedCategory == .fixedDeposits || selectedCategory == .ppf || selectedCategory == .savings) ? interestRate : nil
        asset.maturityDate = selectedCategory == .fixedDeposits ? maturityDate : nil
        asset.bankName = bankName.isEmpty ? nil : bankName
        asset.notes = notes
        asset.acquisitionDate = acquisitionDate
        asset.tags = tagsString.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        asset.lastUpdated = Date()
        dismiss()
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
