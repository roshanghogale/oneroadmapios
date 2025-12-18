import SwiftUI
import SDWebImageSwiftUI
import FirebaseFirestore
import Combine

struct StoryPage: View {
    let story: Story
    let onComplete: () -> Void
    @Binding var currentIndex: Int
    @State private var progress: Double = 0.0
    @State private var timer: AnyCancellable?
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background Image
                WebImage(url: URL(string: story.imageUrl))
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .ignoresSafeArea(.all)
                
                // Gradient Overlay
                LinearGradient(gradient: Gradient(colors: [Color.black.opacity(0.6), Color.clear]), startPoint: .bottom, endPoint: .top)
                    .frame(height: 200)
                    .frame(maxHeight: .infinity, alignment: .bottom)
                
                // UI Elements
                VStack(spacing: 12) {
                    // Header
                    HStack {
                        WebImage(url: URL(string: story.iconUrl))
                            .resizable()
                            .scaledToFill()
                            .frame(width: 36, height: 36)
                            .clipShape(Circle())
                            .padding(.leading, 20)
                            .padding(.trailing, 12)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(story.title)
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)
                            Text(story.relativeTime)
                                .font(.system(size: 10))
                                .foregroundColor(.white)
                        }
                        .padding(.vertical, 8)
                        .padding(.leading, 12)
                        .padding(.trailing, 12)
                        
                        Spacer()
                        
                        Button(action: {
                            stopTimer()
                            dismiss()
                        }) {
                            Image(systemName: "xmark")
                                .foregroundColor(.white)
                                .frame(width: 20, height: 20)
                        }
                        .padding(.leading, 12)
                        .padding(.trailing, 20)
                    }
                    .padding(.top, geometry.safeAreaInsets.top + 72) // Doubled top margin (36 * 2)
                    .padding(.horizontal, 12)
                    .background(Color.gray.opacity(0.2)) // Debug background
                    
                    // Progress Bar
                    ProgressView(value: progress, total: 100)
                        .progressViewStyle(LinearProgressViewStyle(tint: .white))
                        .padding(.horizontal, 16)
                    
                    Spacer()
                    
                    // Buttons
                    HStack(spacing: 16) {
                        Button(action: {
                            if let url = URL(string: "https://example.com/post") {
                                UIApplication.shared.open(url)
                            }
                        }) {
                            Text("Open Post")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.black)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 10)
                                .background(Color.white)
                                .cornerRadius(20)
                        }
                        
                        Button(action: {
                            let activityController = UIActivityViewController(activityItems: ["Check out this story: \(story.title)"], applicationActivities: nil)
                            if let windowScene = UIApplication.shared.connectedScenes.first(where: { $0 is UIWindowScene }) as? UIWindowScene,
                               let rootController = windowScene.windows.first?.rootViewController {
                                rootController.present(activityController, animated: true)
                            }
                        }) {
                            HStack(spacing: 6) {
                                Text("Share Family")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(.white)
                                Image(systemName: "square.and.arrow.up")
                                    .foregroundColor(.white)
                                    .font(.system(size: 12))
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(Color.green)
                            .cornerRadius(20)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, geometry.safeAreaInsets.bottom + 48) // Increased bottom margin
                }
                .frame(width: geometry.size.width)
            }
        }
        .ignoresSafeArea(.all)
        .onAppear {
            startTimer()
            UserDefaults.standard.set(true, forKey: "viewed_\(story.id)")
            print("Loading image: \(story.imageUrl)")
            print("Screen size: \(UIScreen.main.bounds)")
            print("Top safe area inset: \((UIApplication.shared.connectedScenes.first(where: { $0 is UIWindowScene }) as? UIWindowScene)?.windows.first?.safeAreaInsets.top ?? 0)")
            print("Bottom safe area inset: \((UIApplication.shared.connectedScenes.first(where: { $0 is UIWindowScene }) as? UIWindowScene)?.windows.first?.safeAreaInsets.bottom ?? 0)")
        }
        .onDisappear {
            stopTimer()
        }
        .onChange(of: currentIndex) { _ in
            startTimer()
        }
        .onChange(of: story.id) { _ in
            startTimer()
        }
    }
    
    private func startTimer() {
        stopTimer()
        progress = 0
        timer = Timer.publish(every: 0.1, on: .main, in: .common)
            .autoconnect()
            .sink { _ in
                if progress < 100 {
                    progress += 2 // 5-second duration
                } else {
                    stopTimer()
                    onComplete()
                }
            }
    }
    
    private func stopTimer() {
        timer?.cancel()
        timer = nil
    }
}
