import SwiftUI
import SwiftData
import Charts

struct CreditScoreView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \CreditScoreEntry.date, order: .forward) var scores: [CreditScoreEntry]
    @State private var showingAddSheet = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                // Top Chart Section
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text("Credit Score Trends")
                                .font(.title.bold())
                            Text("Track your creditworthiness across bureaus")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button(action: { showingAddSheet = true }) {
                            Label("Update Scores", systemImage: "plus")
                                .font(.headline)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(Color.accentColor)
                                .foregroundStyle(.white)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                    
                    Chart {
                        ForEach(scores) { entry in
                            if let cibil = entry.cibil {
                                LineMark(
                                    x: .value("Date", entry.date),
                                    y: .value("CIBIL", cibil)
                                )
                                .foregroundStyle(.green)
                                .symbol(by: .value("Bureau", "CIBIL"))
                            }
                            
                            if let crif = entry.crif {
                                LineMark(
                                    x: .value("Date", entry.date),
                                    y: .value("CRIF", crif)
                                )
                                .foregroundStyle(.blue)
                                .symbol(by: .value("Bureau", "CRIF"))
                            }
                            
                            if let experian = entry.experian {
                                LineMark(
                                    x: .value("Date", entry.date),
                                    y: .value("Experian", experian)
                                )
                                .foregroundStyle(.orange)
                                .symbol(by: .value("Bureau", "Experian"))
                            }
                        }
                    }
                    .frame(height: 300)
                    .chartYScale(domain: 300...900)
                    .padding()
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                }
                
                // History Table
                VStack(alignment: .leading, spacing: 16) {
                    Text("History")
                        .font(.headline)
                    
                    VStack(spacing: 0) {
                        HStack {
                            Text("Date").frame(maxWidth: .infinity, alignment: .leading)
                            Text("CIBIL").frame(width: 80)
                            Text("CRIF").frame(width: 80)
                            Text("Experian").frame(width: 80)
                            Text("").frame(width: 40)
                        }
                        .font(.subheadline.bold())
                        .foregroundStyle(.secondary)
                        .padding(.bottom, 12)
                        
                        Divider()
                        
                        ForEach(scores.reversed()) { entry in
                            HStack {
                                Text(entry.date.formatted(date: .abbreviated, time: .omitted))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                
                                ScoreCell(score: entry.cibil)
                                    .frame(width: 80)
                                
                                ScoreCell(score: entry.crif)
                                    .frame(width: 80)
                                
                                ScoreCell(score: entry.experian)
                                    .frame(width: 80)
                                
                                Button(role: .destructive) {
                                    modelContext.delete(entry)
                                } label: {
                                    Image(systemName: "trash")
                                }
                                .buttonStyle(.plain)
                                .frame(width: 40)
                            }
                            .padding(.vertical, 12)
                            Divider()
                        }
                    }
                }
                .padding()
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 20))
            }
            .padding(32)
        }
        .sheet(isPresented: $showingAddSheet) {
            AddCreditScoreSheet()
        }
    }
}

struct ScoreCell: View {
    let score: Int?
    
    var body: some View {
        if let score = score {
            Text("\(score)")
                .font(.body.monospacedDigit().bold())
                .foregroundStyle(scoreColor(score))
        } else {
            Text("-")
                .foregroundStyle(.secondary)
        }
    }
    
    func scoreColor(_ score: Int) -> Color {
        if score >= 750 { return .green }
        if score >= 650 { return .orange }
        return .red
    }
}

struct AddCreditScoreSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var date = Date()
    @State private var cibil = ""
    @State private var crif = ""
    @State private var experian = ""
    @State private var notes = ""
    
    var body: some View {
        NavigationStack {
            Form {
                DatePicker("Date", selection: $date, displayedComponents: .date)
                
                Section("Bureaus") {
                    HStack {
                        Text("CIBIL")
                        Spacer()
                        TextField("300-900", text: $cibil)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 100)
                    }
                    
                    HStack {
                        Text("CRIF")
                        Spacer()
                        TextField("300-900", text: $crif)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 100)
                    }
                    
                    HStack {
                        Text("Experian")
                        Spacer()
                        TextField("300-900", text: $experian)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 100)
                    }
                }
                
                Section("Notes") {
                    TextField("Notes", text: $notes, axis: .vertical)
                        .lineLimit(3)
                }
            }
            .formStyle(.grouped)
            .navigationTitle("Update Credit Scores")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveEntry()
                    }
                }
            }
        }
        .frame(width: 400, height: 500)
    }
    
    private func saveEntry() {
        let entry = CreditScoreEntry(
            date: date,
            cibil: Int(cibil),
            crif: Int(crif),
            experian: Int(experian),
            notes: notes
        )
        modelContext.insert(entry)
        dismiss()
    }
}
