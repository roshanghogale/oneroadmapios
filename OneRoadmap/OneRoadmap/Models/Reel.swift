import FirebaseFirestore

struct Reel: Identifiable, Equatable {
    let id: String
    let title: String
    let videoUrl: String
    let description: String
    let documentIdWebUrl: String?
    let iconUrl: String?
    var likeCount: Int
    var viewCount: Int
    let createdAt: Timestamp
    var videoPath: String?
    
    // Swift can automatically derive Equatable if all properties are Equatable
    // No need to implement == manually unless custom equality is required
}
