import Foundation
import FirebaseFirestore


class CareerRoadmapsViewModel: ObservableObject {
    @Published var roadmaps: [CareerRoadmaps] = []

    init() {
        fetchRoadmaps()
    }

    func fetchRoadmaps() {
        let db = Firestore.firestore()
        print("Fetching career roadmaps from Firestore...")

        db.collection("carrierRoadMaps")
            .order(by: "timestamp", descending: true)
            .addSnapshotListener { snapshot, error in
                if let error = error {
                    print("Error fetching documents: \(error.localizedDescription)")
                    return
                }

                guard let documents = snapshot?.documents else {
                    print("No documents found in 'carrierRoadMaps'.")
                    return
                }

                self.roadmaps = documents.compactMap { doc -> CareerRoadmaps? in
                    do {
                        let roadmap = try doc.data(as: CareerRoadmaps.self)
                        print("Loaded roadmap: \(roadmap.title)")
                        return roadmap
                    } catch {
                        print("Error decoding document: \(error)")
                        return nil
                    }
                }

                print("Total roadmaps loaded: \(self.roadmaps.count)")
            }
    }
}
