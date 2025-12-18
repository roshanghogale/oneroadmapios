import Foundation
import FirebaseFirestore

struct CurrentAffairs: Identifiable {
    let id: String
    var date: String
    var imageUrl: String
    var pdfUrl: String
    
    init(id: String,date: String, imageUrl: String, pdfUrl: String) {
        self.id = id
        self.date = date
        self.imageUrl = imageUrl
        self.pdfUrl = pdfUrl
    }
}
