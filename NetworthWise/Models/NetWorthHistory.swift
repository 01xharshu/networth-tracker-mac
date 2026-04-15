import Foundation
import SwiftData

@Model
final class NetWorthHistory {
    var id: UUID = UUID()
    var date: Date
    var totalAssets: Double
    var totalLiabilities: Double
    
    var netWorth: Double {
        totalAssets - totalLiabilities
    }
    
    init(date: Date, totalAssets: Double, totalLiabilities: Double) {
        self.date = date
        self.totalAssets = totalAssets
        self.totalLiabilities = totalLiabilities
    }
}
