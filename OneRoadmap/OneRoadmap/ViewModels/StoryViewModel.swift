import SwiftUI
import FirebaseFirestore
import Combine

class StoryViewModel: ObservableObject {
    @Published var recentItems: [RecentItem] = []
    @Published var stories: [Story] = []
    @Published var recentlyOpenedItems: [RecentlyOpenedItem] = []
    @Published var careerRoadmapItems: [CareerRoadmap] = []
    @Published var currentAffairsItems: [CurrentAffairs] = []
    @Published var studentUpdateItems: [StudentUpdateItem] = []
    @Published var jobItems: [RecentItem] = [] // Added for all jobs
    private var db = Firestore.firestore()
    
    func loadStories() {
        db.collection("stories").getDocuments { snapshot, error in
            if let error = error {
                print("Error fetching stories: \(error)")
                return
            }
            guard let documents = snapshot?.documents else {
                print("No documents found")
                return
            }
            self.stories = documents.compactMap { doc in
                let data = doc.data()
                guard let title = data["title"] as? String,
                      let imageUrl = data["imageUrl"] as? String,
                      let uploadTime = data["timestamp"] as? Timestamp,
                      let iconUrl = data["iconUrl"] as? String,
                      let isMainStory = data["isMainStory"] as? Bool else {
                    return nil
                }
                let viewed = UserDefaults.standard.bool(forKey: "viewed_\(doc.documentID)")
                return Story(id: doc.documentID, title: title, imageUrl: imageUrl, uploadTime: uploadTime, iconUrl: iconUrl, isMainStory: isMainStory, viewed: viewed)
            }
            self.stories.sort { (s1, s2) -> Bool in
                if s1.isMainStory && !s2.isMainStory {
                    return true
                } else if !s1.isMainStory && s2.isMainStory {
                    return false
                } else {
                    return s1.uploadTime.seconds > s2.uploadTime.seconds
                }
            }
        }
    }
    
    func applyMainCategoryFilter(mainCategory: String) {
        DispatchQueue.main.async {
            self.recentItems = self.jobItems
                .filter { $0.mainCategory?.lowercased() == mainCategory.lowercased() }
                .sorted { ($0.timestamp ?? Date()) > ($1.timestamp ?? Date()) }
        }
    }
    
    func applySubCategoryFilter(subCategory: String, mainCategory: String) {
        print("Filtering from cached jobItems for subCategory: \(subCategory)")
        
        DispatchQueue.main.async {
            self.recentItems = self.jobItems
                .filter {
                    ($0.mainCategory?.lowercased() == mainCategory) &&
                    ($0.subCategory?.lowercased() == subCategory.lowercased())
                }
                .sorted {
                    // Safely unwrap timestamps for sorting
                    ($0.timestamp ?? Date()) > ($1.timestamp ?? Date())
                }
        }
    }


    func loadJobItemsIfNeeded(completion: @escaping () -> Void) {
        if !jobItems.isEmpty {
            print("Using cached jobItems")
            completion()
            return
        }

        print("Loading all jobItems from Firestore...")
        db.collection("jobUpdate")
            .order(by: "timestamp", descending: true)
            .getDocuments { (querySnapshot, error) in
                if let error = error {
                    print("Error fetching job items: \(error.localizedDescription)")
                    completion()
                    return
                }

                guard let documents = querySnapshot?.documents else {
                    print("No job items documents found")
                    completion()
                    return
                }

                self.jobItems = documents.compactMap { doc in
                    let data = doc.data()
                    let timestamp = (data["timestamp"] as? Timestamp)?.dateValue() ?? Date()
                    return RecentItem(
                        id: doc.documentID,
                        title: data["title"] as? String ?? "",
                        salary: data["salary"] as? Int,
                        lastDate: data["lastDate"] as? String ?? "",
                        timeAgo: TimeAgoUtil.getTimeAgo(timestamp),
                        iconUrl: data["iconUrl"] as? String ?? "",
                        pdfUrl: data["pdfUrl"] as? String,
                        timestamp: timestamp,
                        mainCategory: data["mainCategory"] as? String,
                        secondaryCategory: data["secondaryCategory"] as? String,
                        subCategory: data["subCategory"] as? String,
                        note: data["note"] as? String,
                        details: data["details"] as? String,
                        applicationLink: data["applicationLink"] as? String
                    )
                }

                print("Loaded and cached \(self.jobItems.count) jobItems")
                DispatchQueue.main.async {
                    completion()
                }
            }
    }
    
    func loadRecentItemsMain(forMainCategory category: String, completion: (([RecentItem]) -> Void)? = nil) {
        print("Loading recent items for category: \(category)")
        
        db.collection("jobUpdate")
            .whereField("mainCategory", isEqualTo: category)
            .order(by: "timestamp", descending: true)
            .getDocuments { (querySnapshot, error) in
                if let error = error {
                    print("Error fetching items for \(category): \(error.localizedDescription)")
                    completion?([])
                    return
                }
                guard let documents = querySnapshot?.documents else {
                    print("No documents found for category: \(category)")
                    completion?([])
                    return
                }

                let items = documents.compactMap { doc -> RecentItem? in
                    let data = doc.data()
                    let title = data["title"] as? String ?? ""
                    let salary = data["salary"] as? Int
                    let lastDate = data["lastDate"] as? String ?? ""
                    let iconUrl = data["iconUrl"] as? String ?? ""
                    let pdfUrl = data["pdfUrl"] as? String
                    let timestamp = data["timestamp"] as? Timestamp ?? Timestamp(date: Date())
                    
                    let mainCategory = data["mainCategory"] as? String
                    let secondaryCategory = data["secondaryCategory"] as? String
                    let subCategory = data["subCategory"] as? String
                    let note = data["note"] as? String
                    let details = data["details"] as? String
                    let applicationLink = data["applicationLink"] as? String

                    return RecentItem(
                        id: doc.documentID,
                        title: title,
                        salary: salary,
                        lastDate: lastDate,
                        timeAgo: TimeAgoUtil.getTimeAgo(timestamp.dateValue()),
                        iconUrl: iconUrl,
                        pdfUrl: pdfUrl,
                        timestamp: timestamp.dateValue(),
                        mainCategory: mainCategory,
                        secondaryCategory: secondaryCategory,
                        subCategory: subCategory,
                        note: note,
                        details: details,
                        applicationLink: applicationLink
                    )
                }

                DispatchQueue.main.async {
                    self.recentItems = items
                    print("Loaded \(items.count) items for \(category)")
                    completion?(items)
                }
            }
    }

    
    func loadRecentItems() {
        print("Loading recent items from Firestore...")
        db.collection("jobUpdate")
            .order(by: "timestamp", descending: true)
            .limit(to: 4)
            .getDocuments { (querySnapshot, error) in
                if let error = error {
                    print("Error fetching recent items: \(error.localizedDescription)")
                    return
                }
                guard let documents = querySnapshot?.documents else {
                    print("No recent items documents found")
                    return
                }
                print("Fetched \(documents.count) documents")
                self.recentItems = documents.compactMap { doc in
                    let data = doc.data()
                    let timestamp = data["timestamp"] as? Timestamp ?? Timestamp(date: Date())
                    return RecentItem(
                        id: doc.documentID,
                        title: data["title"] as? String ?? "",
                        salary: data["salary"] as? Int,
                        lastDate: data["lastDate"] as? String ?? "",
                        timeAgo: TimeAgoUtil.getTimeAgo(timestamp.dateValue()),
                        iconUrl: data["iconUrl"] as? String ?? "",
                        pdfUrl: data["pdfUrl"] as? String,
                        timestamp: timestamp.dateValue(),
                        mainCategory: data["mainCategory"] as? String,
                        secondaryCategory: data["secondaryCategory"] as? String,
                        subCategory: data["subCategory"] as? String,
                        note: data["note"] as? String,
                        details: data["details"] as? String,
                        applicationLink: data["applicationLink"] as? String
                    )
                }
                print("Loaded \(self.recentItems.count) recent items")
            }
    }
    
    func loadRecentlyOpenedItems() {
        print("Loading recently opened items from Firestore...")
        db.collection("jobUpdate")
            .order(by: "timestamp", descending: true)
            .limit(to: 4)
            .getDocuments { (querySnapshot, error) in
                if let error = error {
                    print("Error fetching recently opened items: \(error.localizedDescription)")
                    return
                }
                guard let documents = querySnapshot?.documents else {
                    print("No recently opened items documents found")
                    return
                }
                print("Fetched \(documents.count) recently opened documents")
                self.recentlyOpenedItems = documents.compactMap { doc in
                    do {
                        let data = doc.data()
                        let logoResId = data["iconUrl"] as? String ?? ""
                        let lastDate = data["lastDate"] as? String ?? ""
                        let type = data["mainCategory"] as? String ?? ""
                        let title = data["title"] as? String ?? ""
                        let timestamp = data["timestamp"] as? Timestamp ?? Timestamp(date: Date())
                        let note = data["note"] as? String
                        let details = data["details"] as? String
                        let applicationLink = data["applicationLink"] as? String
                        return RecentlyOpenedItem(
                            id: doc.documentID,
                            logoResId: logoResId,
                            lastDate: lastDate,
                            type: type,
                            title: title,
                            timestamp: timestamp.dateValue(),
                            note: note,
                            details: details,
                            applicationLink: applicationLink
                        )
                    } catch {
                        print("Failed to decode document \(doc.documentID): \(error)")
                        return nil
                    }
                }
                print("Loaded \(self.recentlyOpenedItems.count) recently opened items")
            }
    }
    
    func loadCareerRoadmapItems() {
        print("Loading career roadmap items from Firestore...")
        db.collection("reels").getDocuments { snapshot, error in
            if let error = error {
                print("Error fetching career roadmap items: \(error)")
                return
            }
            
            guard let documents = snapshot?.documents else {
                print("No career roadmap documents found")
                return
            }
            
            let items = documents.compactMap { doc -> CareerRoadmap? in
                let data = doc.data()
                guard let imageUrl = data["imageUrl"] as? String,
                      let viewCount = data["viewCount"] as? Int,
                      let title = data["title"] as? String else {
                    print("Invalid data for document \(doc.documentID)")
                    return nil
                }
                return CareerRoadmap(id: doc.documentID, imageUrl: imageUrl, viewCount: viewCount, title: title)
            }
            
            DispatchQueue.main.async {
                self.careerRoadmapItems = items
                print("Loaded \(self.careerRoadmapItems.count) career roadmap items")
            }
        }
    }
    
    func loadCurrentAffairsItems() {
        print("Loading current affairs items from Firestore...")
        db.collection("currentAffairs").getDocuments { snapshot, error in
            if let error = error {
                print("Error fetching current affairs items: \(error)")
                return
            }
            
            guard let documents = snapshot?.documents else {
                print("No current affairs documents found")
                return
            }
            
            let items = documents.compactMap { doc -> CurrentAffairs? in
                let data = doc.data()
                guard let date = data["selectedDate"] as? String,
                      let imageUrl = data["imageUrl"] as? String,
                      let pdfUrl = data["pdfUrl"] as? String else {
                    print("Invalid data for document \(doc.documentID)")
                    return nil
                }
                return CurrentAffairs(id: doc.documentID, date: date, imageUrl: imageUrl, pdfUrl: pdfUrl)
            }
            
            DispatchQueue.main.async {
                self.currentAffairsItems = items
                print("Loaded \(self.currentAffairsItems.count) current affairs items")
            }
        }
    }
    
    func loadStudentUpdateItems() {
        print("Loading student update items from Firestore...")
        db.collection("studentUpdates").getDocuments { snapshot, error in
            if let error = error {
                print("Error fetching student update items: \(error)")
                return
            }
            
            guard let documents = snapshot?.documents else {
                print("No student update documents found")
                return
            }
            
            let items = documents.compactMap { doc -> StudentUpdateItem? in
                let data = doc.data()
                guard let imageUrl = data["imageUrl"] as? String,
                      let pdfUrl = data["pdfUrl"] as? String else {
                    print("Invalid data for document \(doc.documentID)")
                    return nil
                }
                return StudentUpdateItem(id: doc.documentID, imageUrl: imageUrl, pdfUrl: pdfUrl)
            }
            
            DispatchQueue.main.async {
                self.studentUpdateItems = items
                print("Loaded \(self.studentUpdateItems.count) student update items")
            }
        }
    }
    
    func loadJobItems() {
        print("Loading job items from Firestore...")
        db.collection("jobUpdate")
            .order(by: "timestamp", descending: true)
            .getDocuments { (querySnapshot, error) in
                if let error = error {
                    print("Error fetching job items: \(error.localizedDescription)")
                    return
                }
                guard let documents = querySnapshot?.documents else {
                    print("No job items documents found")
                    return
                }
                print("Fetched \(documents.count) job documents")
                self.jobItems = documents.compactMap { doc in
                    do {
                        let data = doc.data()
                        let title = data["title"] as? String ?? ""
                        let salary = data["salary"] as? Int
                        let lastDate = data["lastDate"] as? String ?? ""
                        let iconUrl = data["iconUrl"] as? String ?? ""
                        let timestamp = data["timestamp"] as? Timestamp ?? Timestamp(date: Date())
                        let note = data["note"] as? String
                        let details = data["details"] as? String
                        let applicationLink = data["applicationLink"] as? String
                        return RecentItem(
                            id: doc.documentID,
                            title: title,
                            salary: salary,
                            lastDate: lastDate,
                            timeAgo: TimeAgoUtil.getTimeAgo(timestamp.dateValue()),
                            iconUrl: iconUrl,
                            pdfUrl: data["pdfUrl"] as? String,
                            timestamp: timestamp.dateValue(),
                            note: note,
                            details: details,
                            applicationLink: applicationLink
                        )
                    } catch {
                        print("Failed to decode document \(doc.documentID): \(error)")
                        return nil
                    }
                }
                print("Loaded \(self.jobItems.count) job items")
            }
    }
}
