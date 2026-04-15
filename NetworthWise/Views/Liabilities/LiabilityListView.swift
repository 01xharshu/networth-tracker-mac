import SwiftUI
import SwiftData

struct LiabilityListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Liability.currentBalance, order: .reverse) var liabilities: [Liability]
    @State private var showingAddSheet = false
    @State private var liabilityToEdit: Liability?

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

                Divider().frame(height: 40)

                VStack(alignment: .leading) {
                    Text("Loan Count")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text("\(liabilities.count)")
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
                        .contentShape(Rectangle())
                        .onTapGesture {
                            liabilityToEdit = liability
                        }
                        .contextMenu {
                            Button {
                                liabilityToEdit = liability
                            } label: {
                                Label("Edit", systemImage: "pencil")
                            }

                            Divider()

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
        .sheet(item: $liabilityToEdit) { liability in
            AddLiabilitySheet(editingLiability: liability)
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

                ProgressView(value: max(0, min(1, 1 - (liability.currentBalance / max(liability.principal, 1)))))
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

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 8)
    }
}
