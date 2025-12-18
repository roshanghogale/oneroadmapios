import SwiftUI
import AVKit
import FirebaseFirestore

struct ReelView: View {
    @Binding var reel: Reel
    @ObservedObject var viewModel: ReelsViewModel
    @State private var player: AVPlayer?
    @State private var isVisible = false
    @State private var viewCountTimer: Timer?

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.black.ignoresSafeArea()

                if let player = player {
                    VideoPlayer(player: player)
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                        .onAppear { checkVisibility() }
                        .onChange(of: isVisible) { playing in
                            playing ? player.play() : player.pause()
                        }
                }

                LinearGradient(
                    gradient: Gradient(colors: [.black.opacity(0.9), .clear, .black.opacity(0.9)]),
                    startPoint: .top,
                    endPoint: .bottom
                ).ignoresSafeArea()

                VStack {
                    Spacer()

                    VStack(spacing: 12) {
                        HStack {
                            Spacer()
                            VStack {
                                Button {
                                    withAnimation {
                                        viewModel.likeReel(id: reel.id)
                                    }
                                } label: {
                                    Image(systemName: viewModel.hasLikedReel(reel.id) ? "heart.fill" : "heart")
                                        .resizable()
                                        .frame(width: 28, height: 28)
                                        .foregroundColor(viewModel.hasLikedReel(reel.id) ? .red : .white)
                                        .padding(12)
                                        .background(.ultraThinMaterial)
                                        .clipShape(Circle())
                                }

                                Text("\(reel.likeCount) Likes")
                                    .foregroundColor(.white)
                                    .font(.caption)
                            }
                            .padding(.trailing, 16)
                        }

                        HStack(spacing: 8) {
                            AsyncImage(url: URL(string: reel.iconUrl ?? "")) { image in
                                image.resizable()
                            } placeholder: {
                                Image("profile")
                            }
                            .frame(width: 42, height: 42)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.white, lineWidth: 1))

                            VStack(alignment: .leading) {
                                Text(reel.title)
                                    .font(.headline)
                                    .foregroundColor(.white)
                                Text(calculateTimeAgo(reel.createdAt.dateValue()))
                                    .font(.caption2)
                                    .foregroundColor(.white.opacity(0.8))
                            }

                            Spacer()
                        }
                        .padding(.horizontal, 16)

                        HStack {
                            Text(reel.description)
                                .font(.body)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Spacer()
                        }
                        .padding(.horizontal, 16)

                        HStack(spacing: 12) {
                            Button(action: {
                                if let urlStr = reel.documentIdWebUrl, let url = URL(string: urlStr) {
                                    UIApplication.shared.open(url)
                                }
                            }) {
                                Text("Open Post")
                                    .foregroundColor(.white)
                                    .padding(.vertical, 8)
                                    .padding(.horizontal, 24)
                                    .background(Color.purple)
                                    .clipShape(Capsule())
                            }

                            HStack(spacing: 4) {
                                Image(systemName: "calendar")
                                    .resizable()
                                    .frame(width: 16, height: 16)
                                    .foregroundColor(.white)
                                Text(formatUploadDate(reel.createdAt.dateValue()))
                                    .font(.caption)
                                    .foregroundColor(.white)
                            }

                            Spacer()
                        }
                        .padding(.horizontal, 16)
                    }
                    .padding(.bottom, 40)
                }
            }
            .background(
                GeometryReader { proxy in
                    Color.clear.preference(
                        key: ViewOffsetKey.self,
                        value: proxy.frame(in: .named("scroll")).minY
                    )
                }
            )
        }
        .coordinateSpace(name: "scroll")
        .onPreferenceChange(ViewOffsetKey.self) { offset in
            let screenHeight = UIScreen.main.bounds.height
            let minY = offset
            let maxY = minY + screenHeight
            isVisible = (minY >= -screenHeight && maxY <= screenHeight * 2)

            if isVisible && viewModel.visibleReelId != reel.id {
                viewModel.visibleReelId = reel.id
            }
        }
        .onAppear {
            setupPlayer()
            if isVisible {
                scheduleViewCountUpdate()
            }
        }
        .onDisappear {
            player?.pause()
            NotificationCenter.default.removeObserver(self, name: .AVPlayerItemDidPlayToEndTime, object: player?.currentItem)
            viewCountTimer?.invalidate()
        }
    }

    private func setupPlayer() {
        if let localPath = reel.videoPath {
            player = AVPlayer(url: URL(fileURLWithPath: localPath))
        } else if let remoteUrl = URL(string: reel.videoUrl) {
            player = AVPlayer(url: remoteUrl)
        }

        player?.actionAtItemEnd = .none

        NotificationCenter.default.addObserver(forName: .AVPlayerItemDidPlayToEndTime, object: player?.currentItem, queue: .main) { _ in
            player?.seek(to: .zero)
            player?.play()
        }

        DispatchQueue.main.async {
            if isVisible {
                player?.play()
            }
        }
    }

    private func scheduleViewCountUpdate() {
        viewCountTimer?.invalidate()
        viewCountTimer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: false) { _ in
            if isVisible {
                viewModel.updateViewCount(id: reel.id)
            }
        }
    }

    private func checkVisibility() {
        if viewModel.visibleReelId == reel.id && isVisible {
            player?.play()
        }
    }
}

struct ViewOffsetKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

// MARK: - Preview
struct ReelView_Previews: PreviewProvider {
    @State static var previewReel = Reel(
        id: "1",
        title: "पोलीस नोकरी",
        videoUrl: "https://example.com/video.mp4",
        description: "कॉंस्टेबलसाठी २५ रिक्त पदांसाठी SSC भरती, कोणताही पदवीधर अर्ज करू शकतो",
        documentIdWebUrl: "https://example.com",
        iconUrl: "https://example.com/icon.png",
        likeCount: 32,
        viewCount: 100,
        createdAt: Timestamp(date: Date()),
        videoPath: nil
    )

    static var previews: some View {
        ReelView(reel: $previewReel, viewModel: ReelsViewModel())
    }
}

