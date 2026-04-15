import Foundation
import SwiftData

@Model
final class CreditScoreEntry {
    var id: UUID = UUID()
    var date: Date
    var cibil: Int?
    var crif: Int?
    var experian: Int?
    var notes: String = ""
    
    init(date: Date, cibil: Int? = nil, crif: Int? = nil, experian: Int? = nil, notes: String = "") {
        self.date = date
        self.cibil = cibil
        self.crif = crif
        self.experian = experian
        self.notes = notes
    }
    
    var averageScore: Double? {
        let scores = [cibil, crif, experian].compactMap { Double($0 ?? 0) > 0 ? Double($0!) : nil }
        guard !scores.isEmpty else { return nil }
        return scores.reduce(0, +) / Double(scores.count)
    }
}
