import SwiftUI
import FirebaseFirestore
import Combine
import Foundation

struct RecentlyOpenedItem: Identifiable, Codable {
    @DocumentID var id: String?
    var logoResId: String // URL or placeholder for now
    var lastDate: String
    var type: String
    var title: String
    var timestamp: Date?
    var note: String?
    var details: String?
    var applicationLink: String?
}
