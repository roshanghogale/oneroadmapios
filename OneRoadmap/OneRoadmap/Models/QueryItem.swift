import SwiftUI
import FirebaseFirestore

struct QueryItem: Identifiable, Codable {
    @DocumentID var id: String?
    let name: String
    let education: String
    let title: String
    let type: String
    let uploadTime: Date
    let replyText: String?
    let replyTimestamp: Date?
    let likeBoolean: Bool
    var likedByUsers: [String]

    var reply: Reply? {
        guard let text = replyText, let timestamp = replyTimestamp else { return nil }
        return Reply(name: "One Roadmap", text: text, timestamp: timestamp)
    }
}
