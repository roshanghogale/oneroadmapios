import SwiftUI
import FirebaseFirestore
import Combine

struct StoryViewer: View {
    let stories: [Story]
    @State private var currentIndex: Int
    @Environment(\.dismiss) var dismiss
    
    init(stories: [Story], initialIndex: Int) {
        self.stories = stories
        self._currentIndex = State(initialValue: initialIndex)
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.black
                    .ignoresSafeArea(.all)
                
                TabView(selection: $currentIndex) {
                    ForEach(stories.indices, id: \.self) { index in
                        StoryPage(
                            story: stories[index],
                            onComplete: {
                                if index < stories.count - 1 {
                                    currentIndex = index + 1
                                } else {
                                    dismiss()
                                }
                            },
                            currentIndex: $currentIndex
                        )
                        .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .ignoresSafeArea(.all)
            }
            .gesture(
                DragGesture()
                    .onEnded { value in
                        let screenWidth = geometry.size.width
                        let threshold = screenWidth * 0.2 // 20% of screen width
                        if value.translation.width > threshold && currentIndex > 0 {
                            currentIndex -= 1
                        } else if value.translation.width < -threshold && currentIndex < stories.count - 1 {
                            currentIndex += 1
                        }
                    }
            )
            .onAppear {
                print("StoryViewer size: \(geometry.size)")
            }
        }
        .ignoresSafeArea(.all)
    }
}
