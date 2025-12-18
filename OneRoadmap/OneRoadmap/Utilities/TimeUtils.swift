import Foundation

func calculateTimeAgo(_ date: Date) -> String {
    let now = Date()
    let seconds = now.timeIntervalSince(date)
    let minutes = seconds / 60
    let hours = minutes / 60
    let days = hours / 24
    
    if days > 0 {
        return "\(Int(days))d ago"
    } else if hours > 0 {
        return "\(Int(hours))h ago"
    } else if minutes > 0 {
        return "\(Int(minutes))m ago"
    } else {
        return "\(Int(seconds))s ago"
    }
}

func formatUploadDate(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.dateFormat = "dd MMMM yyyy"
    formatter.locale = Locale(identifier: "mr_IN")
    return formatter.string(from: date)
}
