import SwiftUI
import FirebaseFirestore
import Combine

struct Story: Identifiable {
    let id: String
    let title: String
    let imageUrl: String
    let uploadTime: Timestamp
    let iconUrl: String
    let isMainStory: Bool
    var viewed: Bool
    
    var relativeTime: String {
        let now = Date()
        let uploadDate = uploadTime.dateValue()
        let components = Calendar.current.dateComponents([.second, .minute, .hour, .day], from: uploadDate, to: now)
        
        if let day = components.day, day >= 1 {
            return "\(day)d ago"
        } else if let hour = components.hour, hour >= 1 {
            return "\(hour)h ago"
        } else if let minute = components.minute, minute >= 1 {
            return "\(minute)m ago"
        } else if let second = components.second, second >= 0 {
            return "\(second)s ago"
        } else {
            return "Just now"
        }
    }
}
