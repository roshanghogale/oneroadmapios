import Foundation
import Firebase
import FirebaseFirestore

class ChatViewModel: ObservableObject {
    @Published var chats: [QueryItem] = []

    let db = Firestore.firestore()
    let userId = "dummy_user_123"

    func fetchChats() {
        db.collection("chats")
            .order(by: "uploadTime", descending: true)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let documents = snapshot?.documents, error == nil else { return }

                DispatchQueue.main.async {
                    self?.chats = documents.compactMap { doc in
                        try? doc.data(as: QueryItem.self)
                    }
                }
            }
    }

    func toggleLike(for chat: QueryItem) {
        guard let id = chat.id else { return }
        var updatedUsers = chat.likedByUsers

        if updatedUsers.contains(userId) {
            updatedUsers.removeAll { $0 == userId }
        } else {
            updatedUsers.append(userId)
        }

        db.collection("chats").document(id).updateData([
            "likedByUsers": updatedUsers
        ]) { error in
            if error == nil {
                DispatchQueue.main.async {
                    self.fetchChats()
                }
            }
        }
    }
}
