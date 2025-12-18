import SwiftUI
import FirebaseFirestore
import Combine


struct StoryPreview: View {
    let story: Story
    
    var body: some View {
        VStack {
            ZStack {
                AsyncImage(url: URL(string: story.iconUrl)) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    ProgressView()
                }
                .frame(width: 70, height: 70)
                .clipShape(Circle())
                
                Circle()
                    .stroke(getBorderColor(), lineWidth: 2)
                    .frame(width: 74, height: 74)
            }
            Text(story.title)
                .font(.caption)
                .multilineTextAlignment(.center)
            Text(story.relativeTime)
                .font(.caption2)
                .foregroundColor(.gray)
        }
        .frame(width: 70)
    }
    
    func getBorderColor() -> Color {
        if story.viewed {
            return .gray
        } else if story.isMainStory {
            return .green
        } else {
            return .purple
        }
    }
}
