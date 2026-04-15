import SwiftUI
import SwiftData

struct LiabilityListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Liability.currentBalance, order: .reverse) var liabilities: [Liability]
    @State private var showingAddSheet = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Header stats
            HStack(spacing: 24) {
                VStack(alignment: .leading) {
                    Text("Total Liabilities")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(Formatters.formatCurrency(liabilities.reduce(0) { $0 + $1.currentBalance }))
                        .font(.title.bold())
                }
                
                Spacer()
                
                Button(action: { showingAddSheet = true }) {
                    Label("Add Loan/Debt", systemImage: "minus.circle.fill")
                        .font(.headline)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.orange)
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
            .padding(24)
            .background(.ultraThinMaterial)
            
            List {
                ForEach(liabilities) { liability in
                    LiabilityRow(liability: liability)
                        .contextMenu {
                            Button(role: .destructive) {
                                modelContext.delete(liability)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                }
            }
            .listStyle(.inset)
        }
        .sheet(isPresented: $showingAddSheet) {
            AddLiabilitySheet()
        }
    }
}

struct LiabilityRow: View {
    let liability: Liability
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: "building.columns.fill")
                .font(.title2)
                .foregroundStyle(.orange)
                .frame(width: 48, height: 48)
                .background(Color.orange.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            
            VStack(alignment: .leading, spacing: 2) {
                Text(liability.name)
                    .font(.headline)
                Text(liability.bankName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                ProgressView(value: 1 - (liability.currentBalance / liability.principal))
                    .progressViewStyle(.linear)
                    .tint(.orange)
                    .frame(width: 200)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text(Formatters.formatCurrency(liability.currentBalance))
                    .font(.headline.monospacedDigit())
                Text("EMI: \(Formatters.formatCurrency(liability.emiAmount))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 8)
    }
}
