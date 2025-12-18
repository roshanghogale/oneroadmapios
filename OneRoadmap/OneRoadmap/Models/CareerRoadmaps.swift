import Foundation
import FirebaseFirestore

struct CareerRoadmaps: Identifiable, Codable {
    @DocumentID var id: String?
    var title: String
    var educationCategory: String
    var pdfUrl: String
    var imageUrl: String
    var timestamp: Date
    var notification: Bool? // Optional to support extra field
}

