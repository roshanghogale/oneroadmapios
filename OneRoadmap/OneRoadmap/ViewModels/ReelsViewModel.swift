import Combine
import FirebaseFirestore
import FirebaseStorage

class ReelsViewModel: ObservableObject {
    @Published var reels: [Reel] = []
    @Published var visibleReelId: String?
    private var db = Firestore.firestore()
    private var storage = Storage.storage()
    private let cacheDir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0].appendingPathComponent("videos")
    private var videosToDownload = 0
    private var videosDownloaded = 0
    
    init() {
        do {
            try FileManager.default.createDirectory(at: cacheDir, withIntermediateDirectories: true)
            print("Cache directory created at: \(cacheDir.path)")
        } catch {
            print("Failed to create cache directory: \(error)")
        }
        fetchReels()
    }
    
    func fetchReels() {
        db.collection("reels").addSnapshotListener { snapshot, error in
            if let error = error {
                print("Error fetching reels: \(error.localizedDescription)")
                return
            }
            guard let documents = snapshot?.documents else {
                print("No documents found in reels collection")
                return
            }
            self.videosToDownload = documents.count
            self.videosDownloaded = 0
            
            self.reels = documents.compactMap { document in
                let data = document.data()
                guard let title = data["title"] as? String,
                      let videoUrl = data["videoUrl"] as? String,
                      let description = data["description"] as? String,
                      let likeCount = data["likeCount"] as? Int,
                      let viewCount = data["viewCount"] as? Int,
                      let createdAt = data["timestamp"] as? Timestamp else {
                    print("Failed to parse document \(document.documentID): \(data)")
                    return nil
                }
                return Reel(
                    id: document.documentID,
                    title: title,
                    videoUrl: videoUrl,
                    description: description,
                    documentIdWebUrl: data["documentIdWebUrl"] as? String,
                    iconUrl: data["iconUrl"] as? String,
                    likeCount: likeCount,
                    viewCount: viewCount,
                    createdAt: createdAt,
                    videoPath: nil
                )
            }.sorted { $0.createdAt.seconds > $1.createdAt.seconds }
            
            print("Fetched \(self.reels.count) reels, starting downloads")
            self.downloadVideos()
        }
    }
    
    private func downloadVideos() {
        for (index, reel) in reels.enumerated() {
            guard let url = URL(string: reel.videoUrl) else {
                print("Invalid video URL for reel \(reel.id): \(reel.videoUrl)")
                self.videosDownloaded += 1
                self.checkBatchUpdate()
                continue
            }
            
            let storageRef = storage.reference(forURL: reel.videoUrl)
            let localFile = cacheDir.appendingPathComponent(storageRef.name)
            
            if FileManager.default.fileExists(atPath: localFile.path) {
                self.reels[index].videoPath = localFile.path
                self.videosDownloaded += 1
                self.checkBatchUpdate()
                print("Video already cached for reel \(reel.id): \(localFile.path)")
            } else {
                storageRef.write(toFile: localFile) { url, error in
                    if let error = error {
                        print("Error downloading video for reel \(reel.id): \(error.localizedDescription)")
                        self.videosDownloaded += 1
                        self.checkBatchUpdate()
                        return
                    }
                    self.reels[index].videoPath = localFile.path
                    self.videosDownloaded += 1
                    self.checkBatchUpdate()
                    print("Video downloaded for reel \(reel.id): \(localFile.path)")
                }
            }
        }
    }
    
    private func checkBatchUpdate() {
        if videosDownloaded % 3 == 0 || videosDownloaded == videosToDownload {
            DispatchQueue.main.async {
                self.objectWillChange.send()
                print("Batch update triggered: \(self.videosDownloaded) of \(self.videosToDownload) videos downloaded")
            }
        }
    }
    
    func likeReel(id: String) {
        let likeKey = "liked_\(id)"
        let hasLiked = UserDefaults.standard.bool(forKey: likeKey)

        if let index = reels.firstIndex(where: { $0.id == id }) {
            var updatedReel = reels[index] // make a copy
            if hasLiked {
                updatedReel.likeCount -= 1
                UserDefaults.standard.set(false, forKey: likeKey)
            } else {
                updatedReel.likeCount += 1
                UserDefaults.standard.set(true, forKey: likeKey)
            }

            // Reassign the entire updated reel object — this triggers SwiftUI update
            reels[index] = updatedReel

            db.collection("reels").document(id).updateData([
                "likeCount": updatedReel.likeCount
            ]) { error in
                if let error = error {
                    print("Error updating like count for reel \(id): \(error.localizedDescription)")
                }
            }
        }
    }

    
    func hasLikedReel(_ id: String) -> Bool {
        let likeKey = "liked_\(id)"
        return UserDefaults.standard.bool(forKey: likeKey)
    }
    
    func updateViewCount(id: String) {
        let viewedKey = "viewed_\(id)"
        if !UserDefaults.standard.bool(forKey: viewedKey) {
            if let index = reels.firstIndex(where: { $0.id == id }) {
                reels[index].viewCount += 1
                let newViewCount = reels[index].viewCount
                db.collection("reels").document(id).updateData(["viewCount": newViewCount]) { error in
                    if let error = error {
                        print("Error updating view count for reel \(id): \(error.localizedDescription)")
                    } else {
                        UserDefaults.standard.set(true, forKey: viewedKey)
                        print("View count updated for reel \(id): \(newViewCount)")
                    }
                }
            }
        }
    }
}
