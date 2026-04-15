import SwiftUI
import SwiftData

struct AddLiabilitySheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    var editingLiability: Liability?

    @State private var name = ""
    @State private var bankName = ""
    @State private var principal: Double = 0
    @State private var interestRate: Double = 0
    @State private var tenureMonths: Int = 12
    @State private var emiAmount: Double = 0
    @State private var startDate = Date()
    @State private var currentBalance: Double = 0
    @State private var notes = ""

    private var isEditing: Bool { editingLiability != nil }

    var body: some View {
        NavigationStack {
            Form {
                Section("Loan Details") {
                    TextField("Loan Name (e.g. Home Loan)", text: $name)
                    TextField("Bank/Lender", text: $bankName)
                }

                Section("Financials") {
                    HStack {
                        Text("Principal Amount")
                        Spacer()
                        TextField("Amount", value: $principal, format: .currency(code: "INR"))
                            .multilineTextAlignment(.trailing)
                    }

                    HStack {
                        Text("Current Balance")
                        Spacer()
                        TextField("Amount", value: $currentBalance, format: .currency(code: "INR"))
                            .multilineTextAlignment(.trailing)
                    }

                    HStack {
                        Text("Interest Rate (%)")
                        Spacer()
                        TextField("Rate", value: $interestRate, format: .number)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }

                    Stepper("Tenure: \(tenureMonths) months", value: $tenureMonths, in: 1...360)

                    HStack {
                        Text("EMI Amount")
                        Spacer()
                        TextField("Amount", value: $emiAmount, format: .currency(code: "INR"))
                            .multilineTextAlignment(.trailing)
                    }
                }

                Section("Timeline") {
                    DatePicker("Start Date", selection: $startDate, displayedComponents: .date)
                }

                Section("Notes") {
                    TextField("Notes", text: $notes, axis: .vertical)
                        .lineLimit(3...5)
                }
            }
            .formStyle(.grouped)
            .navigationTitle(isEditing ? "Edit Liability" : "Add New Liability")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(isEditing ? "Update" : "Save") {
                        if isEditing {
                            updateLiability()
                        } else {
                            saveLiability()
                        }
                    }
                    .disabled(name.isEmpty || principal <= 0)
                }
            }
            .onAppear {
                if let liability = editingLiability {
                    populateFields(from: liability)
                }
            }
        }
        .frame(width: 500, height: 650)
    }

    private func populateFields(from liability: Liability) {
        name = liability.name
        bankName = liability.bankName
        principal = liability.principal
        interestRate = liability.interestRate
        tenureMonths = liability.tenureMonths
        emiAmount = liability.emiAmount
        startDate = liability.startDate
        currentBalance = liability.currentBalance
        notes = liability.notes
    }

    private func updateLiability() {
        guard let liability = editingLiability else { return }
        liability.name = name
        liability.bankName = bankName
        liability.principal = principal
        liability.interestRate = interestRate
        liability.tenureMonths = tenureMonths
        liability.emiAmount = emiAmount
        liability.startDate = startDate
        liability.currentBalance = currentBalance > 0 ? currentBalance : principal
        liability.notes = notes
        liability.lastUpdated = Date()
        dismiss()
    }

    private func saveLiability() {
        let newLiability = Liability(
            name: name,
            bankName: bankName,
            principal: principal,
            interestRate: interestRate,
            tenureMonths: tenureMonths,
            emiAmount: emiAmount,
            startDate: startDate,
            currentBalance: currentBalance > 0 ? currentBalance : principal
        )
        newLiability.notes = notes

        modelContext.insert(newLiability)
        dismiss()
    }
}
