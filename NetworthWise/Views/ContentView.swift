import SwiftUI
import SwiftData

struct ContentView: View {
    @Query var assets: [Asset]
    @Query var liabilities: [Liability]
    @State private var selection: NavigationItem? = .dashboard
    
    var netWorth: Double {
        let totalAssets = assets.reduce(0) { $0 + $1.currentValue }
        let totalLiabilities = liabilities.reduce(0) { $0 + $1.currentBalance }
        return totalAssets - totalLiabilities
    }
    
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
            SidebarView(selection: $selection)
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
                    Text("Reports Coming Soon")
                case .settings:
                    SettingsView()
                case .none:
                    DashboardView()
                }
            }
            .navigationTitle(selection?.rawValue ?? "NetworthWise")
            .toolbar {
                ToolbarItem(placement: .status) {
                    HStack(spacing: 8) {
                        Text("Net Worth:")
                            .foregroundStyle(.secondary)
                        Text(Formatters.formatCurrency(netWorth))
                            .font(.headline)
                            .foregroundStyle(netWorth >= 0 ? .primary : .red)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(.ultraThinMaterial)
                    .clipShape(Capsule())
                }
                
                ToolbarItem(placement: .automatic) {
                    Button(action: {
                        // Global search or quick add
                    }) {
                        Label("Search", systemImage: "magnifyingglass")
                    }
                }
            }
        }
    }
}

struct SidebarView: View {
    @Binding var selection: ContentView.NavigationItem?
    
    var body: some View {
        List(ContentView.NavigationItem.allCases, id: \.self, selection: $selection) { item in
            NavigationLink(value: item) {
                Label(item.rawValue, systemImage: item.icon)
            }
        }
        .listStyle(.sidebar)
    }
}

#Preview {
    ContentView()
}
