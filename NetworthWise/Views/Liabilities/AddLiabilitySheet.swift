import SwiftUI
import SwiftData

struct AddLiabilitySheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var bankName = ""
    @State private var principal: Double = 0
    @State private var interestRate: Double = 0
    @State private var tenureMonths: Int = 12
    @State private var emiAmount: Double = 0
    @State private var startDate = Date()
    @State private var currentBalance: Double = 0
    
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
            }
            .formStyle(.grouped)
            .navigationTitle("Add New Liability")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveLiability()
                    }
                    .disabled(name.isEmpty || principal <= 0)
                }
            }
        }
        .frame(width: 500, height: 600)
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
        
        modelContext.insert(newLiability)
        dismiss()
    }
}
