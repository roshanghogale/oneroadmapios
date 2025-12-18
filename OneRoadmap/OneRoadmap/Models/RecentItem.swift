import SwiftUI
import FirebaseFirestore
import Combine
import Foundation

struct RecentItem: Identifiable, Codable {
    @DocumentID var id: String?
    var title: String
    var salary: Int?
    var lastDate: String
    var timeAgo: String?
    var iconUrl: String
    var pdfUrl: String?
    var timestamp: Date?
    var mainCategory: String?
    var secondaryCategory: String?
    var subCategory: String?
    var note: String?
    var details: String?
    var applicationLink: String?

    func formattedSalary() -> String {
        guard let salary = salary else { return "N/A" }
        return "₹\(NumberFormatter.localizedString(from: NSNumber(value: salary), number: .decimal))"
    }
    
    func formattedLastDate() -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd/MM/yy"
        if let date = DateFormatter().date(from: lastDate) {
            return dateFormatter.string(from: date)
        }
        return lastDate
    }
}
