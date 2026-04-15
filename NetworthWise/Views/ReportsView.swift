import SwiftUI
import SwiftData
import Charts

struct ReportsView: View {
    @Query var assets: [Asset]
    @Query var liabilities: [Liability]
    
    @State private var projectionYears: Double = 5
    
    var totalAssets: Double { assets.reduce(0) { $0 + $1.currentValue } }
    var avgReturns: Double = 8.0 // Assume 8% for projection
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                VStack(alignment: .leading) {
                    Text("Financial Reports")
                        .font(.title.bold())
                    Text("Analysis and future projections")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                // Growth Projection
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Text("Portfolio Growth Projection")
                            .font(.headline)
                        Spacer()
                        Text("\(Int(projectionYears)) Years")
                            .font(.subheadline.bold())
                    }
                    
                    Slider(value: $projectionYears, in: 1...20, step: 1)
                    
                    Chart {
                        ForEach(calculateProjection()) { point in
                            LineMark(
                                x: .value("Year", point.year),
                                y: .value("Value", point.value)
                            )
                            .foregroundStyle(.blue)
                            
                            AreaMark(
                                x: .value("Year", point.year),
                                y: .value("Value", point.value)
                            )
                            .foregroundStyle(.blue.opacity(0.1))
                        }
                    }
                    .frame(height: 300)
                    .padding()
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                
                // Monthly Cashflow breakdown (Mock)
                VStack(alignment: .leading, spacing: 16) {
                    Text("Income vs Expense Estimation")
                        .font(.headline)
                    
                    Chart {
                        BarMark(x: .value("Month", "Jan"), y: .value("Value", 100000)).foregroundStyle(.green)
                        BarMark(x: .value("Month", "Jan"), y: .value("Value", -45000)).foregroundStyle(.red)
                        
                        BarMark(x: .value("Month", "Feb"), y: .value("Value", 105000)).foregroundStyle(.green)
                        BarMark(x: .value("Month", "Feb"), y: .value("Value", -48000)).foregroundStyle(.red)
                    }
                    .frame(height: 200)
                    .padding()
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
            }
            .padding(32)
        }
    }
    
    struct ProjectionPoint: Identifiable {
        var id: Int { year }
        let year: Int
        let value: Double
    }
    
    private func calculateProjection() -> [ProjectionPoint] {
        var points: [ProjectionPoint] = []
        let currentMonth = Calendar.current.component(.year, from: Date())
        
        for year in 0...Int(projectionYears) {
            let projectedValue = totalAssets * pow(1 + (avgReturns/100), Double(year))
            points.append(ProjectionPoint(year: currentMonth + year, value: projectedValue))
        }
        return points
    }
}
