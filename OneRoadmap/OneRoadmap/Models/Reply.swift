import Foundation
import FirebaseFirestore

struct Reply: Codable, Identifiable {
    var id: String { UUID().uuidString }
    let name: String
    let text: String
    let timestamp: Date
}
