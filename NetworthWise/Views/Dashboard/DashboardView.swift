import SwiftUI
import SwiftData
import Charts

struct HistoryPoint: Identifiable {
    var id: Date { date }
    let date: Date
    let netWorth: Double
}

struct DashboardView: View {
    @Query var assets: [Asset]
    @Query var liabilities: [Liability]
    @Query var creditScores: [CreditScoreEntry]
    @Query(sort: \NetWorthHistory.date, order: .forward) var historyEntries: [NetWorthHistory]
    @Environment(\.modelContext) private var modelContext

    var totalAssets: Double {
        assets.reduce(0) { $0 + $1.currentValue }
    }

    var totalLiabilities: Double {
        liabilities.reduce(0) { $0 + $1.currentBalance }
    }

    var netWorth: Double {
        totalAssets - totalLiabilities
    }

    var chartData: [HistoryPoint] {
        if historyEntries.isEmpty {
            return mockHistory
        }
        return historyEntries.map { HistoryPoint(date: $0.date, netWorth: $0.netWorth) }
    }

    private var mockHistory: [HistoryPoint] {
        let calendar = Calendar.current
        let now = Date()
        return (0..<6).reversed().map { i in
            let date = calendar.date(byAdding: .month, value: -i, to: now)!
            return HistoryPoint(date: date, netWorth: 800000 + Double(6 - i) * 55000)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                headerSection
                summaryCards
                chartsRow
                bottomSection
            }
            .padding(32)
        }
    }

    // MARK: - Header
    private var headerSection: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Current Net Worth")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(Formatters.formatCurrency(netWorth))
                    .font(.system(size: 42, weight: .bold, design: .rounded))
            }

            Spacer()

            HStack(spacing: 4) {
                Image(systemName: "arrow.up.right")
                Text("+2.4% this month")
            }
            .font(.subheadline.bold())
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color.green.opacity(0.1))
            .foregroundStyle(.green)
            .clipShape(Capsule())

            Button(action: updateAllValues) {
                Image(systemName: "arrow.clockwise")
            }
            .buttonStyle(.plain)
            .help("Recalculate all interest rates and balances")
        }
        .padding(.top)
    }

    // MARK: - Summary Cards
    private var summaryCards: some View {
        HStack(spacing: 20) {
            SummaryCard(title: "Total Assets", value: totalAssets, icon: "arrow.up.right.circle.fill", color: .blue)
            SummaryCard(title: "Total Liabilities", value: totalLiabilities, icon: "arrow.down.left.circle.fill", color: .orange)
            SummaryCard(title: "Monthly Cash Flow", value: 45000, icon: "banknote.fill", color: .green)
        }
    }

    // MARK: - Charts Row
    private var chartsRow: some View {
        HStack(spacing: 24) {
            netWorthChart
            allocationChart
        }
    }

    private var netWorthChart: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Net Worth History")
                .font(.headline)

            Chart(chartData) { history in
                AreaMark(
                    x: .value("Month", history.date),
                    y: .value("Net Worth", history.netWorth)
                )
                .foregroundStyle(
                    .linearGradient(
                        colors: [.blue.opacity(0.3), .blue.opacity(0.0)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .interpolationMethod(.catmullRom)

                LineMark(
                    x: .value("Month", history.date),
                    y: .value("Net Worth", history.netWorth)
                )
                .foregroundStyle(.blue)
                .interpolationMethod(.catmullRom)
                .lineStyle(StrokeStyle(lineWidth: 3))
            }
            .frame(height: 250)
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var allocationChart: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Asset Allocation")
                .font(.headline)

            if assets.isEmpty {
                Text("Add assets to see allocation")
                    .foregroundStyle(.secondary)
                    .frame(height: 250)
                    .frame(maxWidth: .infinity)
            } else {
                Chart(assets) { asset in
                    SectorMark(
                        angle: .value("Value", asset.currentValue),
                        innerRadius: .ratio(0.6),
                        angularInset: 2
                    )
                    .foregroundStyle(by: .value("Category", asset.type))
                    .cornerRadius(4)
                }
                .frame(height: 250)
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    // MARK: - Bottom Section
    private var bottomSection: some View {
        HStack(spacing: 24) {
            creditScoreCard
                .frame(maxWidth: 300)

            topAssetsCard
                .frame(maxWidth: .infinity)
        }
    }

    private var creditScoreCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Credit Score")
                .font(.headline)

            if let score = creditScores.last?.cibil {
                VStack(spacing: 8) {
                    ZStack {
                        Circle()
                            .trim(from: 0, to: 0.75)
                            .stroke(Color.secondary.opacity(0.2), style: StrokeStyle(lineWidth: 12, lineCap: .round))
                            .rotationEffect(.degrees(135))

                        Circle()
                            .trim(from: 0, to: Double(score) / 900 * 0.75)
                            .stroke(scoreColor(score), style: StrokeStyle(lineWidth: 12, lineCap: .round))
                            .rotationEffect(.degrees(135))

                        VStack {
                            Text("\(score)")
                                .font(.system(size: 32, weight: .bold, design: .rounded))
                            Text("CIBIL")
                                .font(.caption.bold())
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(width: 120, height: 120)

                    Text(scoreLevel(score))
                        .font(.caption.bold())
                        .foregroundStyle(scoreColor(score))
                }
                .frame(maxWidth: .infinity)
            } else {
                Text("No data available")
                    .foregroundStyle(.secondary)
                    .frame(height: 120)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var topAssetsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Top Assets")
                .font(.headline)

            if assets.isEmpty {
                Text("No assets yet")
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 20)
            } else {
                let topAssets = Array(assets.sorted(by: { $0.currentValue > $1.currentValue }).prefix(3))
                VStack(spacing: 12) {
                    ForEach(topAssets) { asset in
                        HStack {
                            Image(systemName: asset.icon)
                                .font(.headline)
                                .padding(8)
                                .background(Color.accentColor.opacity(0.1))
                                .clipShape(Circle())

                            VStack(alignment: .leading) {
                                Text(asset.name)
                                    .font(.body.bold())
                                Text(asset.type)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Text(Formatters.formatCurrency(asset.currentValue))
                                .font(.body.monospacedDigit().bold())
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    // MARK: - Helpers
    private func scoreColor(_ score: Int) -> Color {
        if score >= 750 { return .green }
        if score >= 650 { return .orange }
        return .red
    }

    private func scoreLevel(_ score: Int) -> String {
        if score >= 750 { return "EXCELLENT" }
        if score >= 650 { return "GOOD" }
        return "POOR"
    }

    private func updateAllValues() {
        for asset in assets {
            asset.updateCurrentValue()
        }
        for liability in liabilities {
            liability.updateBalance()
        }
        recordHistory()
    }

    private func recordHistory() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        let existing = historyEntries.first { calendar.isDate($0.date, inSameDayAs: today) }

        if let existing = existing {
            existing.totalAssets = totalAssets
            existing.totalLiabilities = totalLiabilities
        } else {
            let newHistory = NetWorthHistory(date: today, totalAssets: totalAssets, totalLiabilities: totalLiabilities)
            modelContext.insert(newHistory)
        }
    }
}

// MARK: - Summary Card
struct SummaryCard: View {
    let title: String
    let value: Double
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(color)
                Spacer()
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(Formatters.formatCurrency(value))
                    .font(.title3.bold())
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(color.opacity(0.1), lineWidth: 1)
        )
    }
}
