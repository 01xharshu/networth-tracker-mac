import SwiftUI
import SwiftData

struct AssetListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Asset.currentValue, order: .reverse) var assets: [Asset]
    @State private var showingAddSheet = false
    @State private var assetToEdit: Asset?
    @State private var searchText = ""
    @State private var filterCategory: AssetCategory? = nil
    @State private var isAdvancedMode = false

    var filteredAssets: [Asset] {
        assets.filter { asset in
            let matchesSearch = searchText.isEmpty || asset.name.localizedCaseInsensitiveContains(searchText) || asset.ticker?.localizedCaseInsensitiveContains(searchText) ?? false
            let matchesCategory = filterCategory == nil || asset.type == filterCategory?.rawValue
            return matchesSearch && matchesCategory
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header stats
            HStack(spacing: 24) {
                VStack(alignment: .leading) {
                    Text("Total Assets")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(Formatters.formatCurrency(assets.reduce(0) { $0 + $1.currentValue }))
                        .font(.title.bold())
                }

                Divider().frame(height: 40)

                VStack(alignment: .leading) {
                    Text("Asset Count")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text("\(assets.count)")
                        .font(.title.bold())
                }

                Spacer()

                Button(action: { showingAddSheet = true }) {
                    Label("Add Asset", systemImage: "plus")
                        .font(.headline)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.accentColor)
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
            .padding(24)
            .background(.ultraThinMaterial)

            // Filters and Mode Toggle
            HStack(spacing: 20) {
                HStack {
                    ForEach(AssetCategory.allCases.prefix(5), id: \.self) { category in
                        FilterChip(title: category.rawValue, isSelected: filterCategory == category) {
                            if filterCategory == category {
                                filterCategory = nil
                            } else {
                                filterCategory = category
                            }
                        }
                    }
                }

                Spacer()

                HStack(spacing: 12) {
                    Toggle("Advanced View", isOn: $isAdvancedMode)
                        .toggleStyle(.switch)

                    TextField("Search assets...", text: $searchText)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 200)
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 12)

            if isAdvancedMode {
                AssetTableView(assets: filteredAssets)
            } else {
                List {
                    ForEach(filteredAssets) { asset in
                        AssetDetailedRow(asset: asset)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                assetToEdit = asset
                            }
                            .contextMenu {
                                Button {
                                    assetToEdit = asset
                                } label: {
                                    Label("Edit", systemImage: "pencil")
                                }

                                Divider()

                                Button(role: .destructive) {
                                    modelContext.delete(asset)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                    }
                }
                .listStyle(.inset)
            }
        }
        .sheet(isPresented: $showingAddSheet) {
            AddAssetSheet()
        }
        .sheet(item: $assetToEdit) { asset in
            AddAssetSheet(editingAsset: asset)
        }
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption.bold())
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.accentColor : Color.secondary.opacity(0.1))
                .foregroundStyle(isSelected ? Color.white : Color.primary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

struct AssetDetailedRow: View {
    let asset: Asset

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: asset.icon)
                .font(.title2)
                .foregroundStyle(.accent)
                .frame(width: 48, height: 48)
                .background(Color.accentColor.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 2) {
                Text(asset.name)
                    .font(.headline)
                HStack {
                    Text(asset.type)
                    if let ticker = asset.ticker {
                        Text("•")
                        Text(ticker)
                    }
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(Formatters.formatCurrency(asset.currentValue))
                    .font(.headline.monospacedDigit())

                if let rate = asset.interestRate {
                    Text("\(String(format: "%.1f", rate))% p.a.")
                        .font(.caption)
                        .foregroundStyle(.green)
                }
            }

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 8)
    }
}

struct AssetTableView: View {
    let assets: [Asset]

    var body: some View {
        Table(assets) {
            TableColumn("Name") { asset in
                HStack {
                    Image(systemName: asset.icon).foregroundStyle(.accent)
                    Text(asset.name)
                }
            }
            TableColumn("Type", value: \.type)
            TableColumn("Value") { asset in
                Text(Formatters.formatCurrency(asset.currentValue))
                    .font(.body.monospacedDigit())
            }
            TableColumn("Ticker") { asset in
                Text(asset.ticker ?? "-")
            }
            TableColumn("Rate") { asset in
                if let rate = asset.interestRate {
                    Text("\(String(format: "%.1f", rate))%")
                } else {
                    Text("-")
                }
            }
            TableColumn("Last Updated") { asset in
                Text(asset.lastUpdated.formatted(date: .abbreviated, time: .omitted))
            }
        }
    }
}
