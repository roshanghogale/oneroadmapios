import Foundation
import FirebaseFirestore

struct CareerRoadmap: Identifiable, Codable {
    let id: String
    let imageUrl: String
    let viewCount: Int
    let title: String
    
    enum CodingKeys: String, CodingKey {
        case id = "documentId"
        case imageUrl
        case viewCount
        case title
    }
}
