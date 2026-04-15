import SwiftUI
import SwiftData

struct ContentView: View {
    @State private var selection: NavigationItem? = .dashboard

    enum NavigationItem: String, CaseIterable, Hashable {
        case dashboard = "Dashboard"
        case assets = "Assets"
        case liabilities = "Liabilities"
        case creditScores = "Credit Scores"
        case reports = "Reports"
        case settings = "Settings"

        var icon: String {
            switch self {
            case .dashboard: return "square.grid.2x2.fill"
            case .assets: return "arrow.up.right.circle.fill"
            case .liabilities: return "arrow.down.left.circle.fill"
            case .creditScores: return "checkmark.shield.fill"
            case .reports: return "doc.text.below.ecg.fill"
            case .settings: return "gearshape.fill"
            }
        }
    }

    var body: some View {
        NavigationSplitView {
            List(NavigationItem.allCases, id: \.self, selection: $selection) { item in
                NavigationLink(value: item) {
                    Label(item.rawValue, systemImage: item.icon)
                }
            }
            .listStyle(.sidebar)
            .navigationSplitViewColumnWidth(min: 180, ideal: 220)
        } detail: {
            Group {
                switch selection {
                case .dashboard:
                    DashboardView()
                case .assets:
                    AssetListView()
                case .liabilities:
                    LiabilityListView()
                case .creditScores:
                    CreditScoreView()
                case .reports:
                    ReportsView()
                case .settings:
                    SettingsView()
                case .none:
                    DashboardView()
                }
            }
            .navigationTitle(selection?.rawValue ?? "NetworthWise")
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Asset.self, Liability.self, CreditScoreEntry.self, NetWorthHistory.self], inMemory: true)
}
