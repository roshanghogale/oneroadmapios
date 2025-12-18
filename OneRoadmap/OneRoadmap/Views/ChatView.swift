import SwiftUI
import FirebaseFirestore

struct ChatView: View {
    @StateObject var viewModel = ChatViewModel()
    @State private var dragOffset: CGFloat = 0
    @StateObject private var carouselTimer = CarouselTimerManager()

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {

                // Top Gradient Header
                ZStack(alignment: .topLeading) {
                    LinearGradient(
                        gradient: Gradient(colors: [Color.white, Color(hex: "036b62")]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(height: 120)

                    VStack(alignment: .leading, spacing: 10) {
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Chat|Support")
                                    .font(.system(size: 24, weight: .bold))

                                Text("येथे करिअर & जॉब संबंधित\nप्रश्न विचारू शकता")
                                    .font(.system(size: 14))
                                    .foregroundColor(.gray)
                            }

                            Spacer()

                            VStack(spacing: 10) {
                                NavigationLink(destination: MyQueriesView()) {
                                    Text("My Queries")
                                        .font(.system(size: 13))
                                        .frame(width: 100)
                                        .padding(.vertical, 6)
                                        .background(Color.white)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 20)
                                                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                        )
                                        .foregroundColor(.black)
                                        .cornerRadius(20)
                                }

                                NavigationLink(destination: AskQueryView()) {
                                    HStack(spacing: 6) {
                                        Image(systemName: "plus")
                                        Text("Ask Query")
                                    }
                                    .font(.system(size: 13))
                                    .frame(width: 100)
                                    .padding(.vertical, 6)
                                    .background(Color(hex: "12a16f"))
                                    .foregroundColor(.white)
                                    .cornerRadius(20)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.top, 32)
                }

                // Today Note
                HStack {
                    Text("Today Note !")
                        .font(.system(size: 18, weight: .semibold))
                    Spacer()
                }
                .padding(.horizontal)
                .padding(.top, 16)

                // Carousel
                GeometryReader { geometry in
                    ZStack {
                        ForEach(0..<4) { index in
                            Image("image1")
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: geometry.size.width, height: 220)
                                .clipped()
                                .cornerRadius(16)
                                .offset(x: CGFloat(index - carouselTimer.currentIndex) * geometry.size.width + dragOffset)
                                .opacity(index == carouselTimer.currentIndex ? 1.0 : 0.0)
                        }

                        VStack {
                            Spacer()
                            HStack(spacing: 6) {
                                ForEach(0..<4) { idx in
                                    Circle()
                                        .fill(idx == carouselTimer.currentIndex ? Color.white : Color.white.opacity(0.5))
                                        .frame(width: 8, height: 8)
                                }
                            }
                            .padding(.bottom, 10)
                        }
                    }
                    .gesture(
                        DragGesture()
                            .onChanged { gesture in
                                dragOffset = gesture.translation.width
                            }
                            .onEnded { gesture in
                                let threshold = geometry.size.width / 3
                                if dragOffset < -threshold && carouselTimer.currentIndex < 3 {
                                    carouselTimer.setIndex(carouselTimer.currentIndex + 1)
                                } else if dragOffset > threshold && carouselTimer.currentIndex > 0 {
                                    carouselTimer.setIndex(carouselTimer.currentIndex - 1)
                                }
                                withAnimation(.easeInOut(duration: 0.5)) {
                                    dragOffset = 0
                                }
                            }
                    )
                }
                .frame(height: 220)
                .padding(.horizontal)

                // Filter Row 1
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        FilterButton(title: "All Query", isSelected: true)
                        FilterButton(title: "Career")
                        FilterButton(title: "Maharashtra job")
                        FilterButton(title: "Banking job")
                    }
                    .padding(.horizontal)
                    .padding(.top, 16)
                }

                // Filter Row 2 (smaller, right-aligned)
                HStack {
                    Spacer()
                    SmallFilterButton(title: "Most Popular")
                    SmallFilterButton(title: "Recent")
                }
                .padding(.horizontal)
                .padding(.top, 8)

                // Chat List
                LazyVStack(spacing: 16) {
                    ForEach(viewModel.chats) { chat in
                        ChatCard(
                            chat: chat,
                            isLiked: chat.likedByUsers.contains("dummy_user_123"),
                            onLikeToggle: {
                                viewModel.toggleLike(for: chat)
                            }
                        )
                    }
                }
                .padding(.horizontal)
                .padding(.top, 20)
            }
            .onAppear {
                viewModel.fetchChats()
                carouselTimer.start()
            }
            .onDisappear {
                carouselTimer.stop()
            }
        }
    }
}

// MARK: - Filter Button
struct FilterButton: View {
    var title: String
    var isSelected: Bool = false

    var body: some View {
        Text(title)
            .font(.system(size: 13))
            .padding(.vertical, 6)
            .padding(.horizontal, 12)
            .background(isSelected ? Color.purple : Color.white)
            .foregroundColor(isSelected ? .white : .black)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.gray.opacity(0.3), lineWidth: isSelected ? 0 : 1)
            )
            .cornerRadius(16)
    }
}

// MARK: - Small Filter Button
struct SmallFilterButton: View {
    var title: String

    var body: some View {
        Text(title)
            .font(.system(size: 10))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.gray.opacity(0.4), lineWidth: 1)
            )
            .cornerRadius(12)
            .foregroundColor(.black)
    }
}

// MARK: - Chat Card
struct ChatCard: View {
    let chat: QueryItem
    let isLiked: Bool
    let onLikeToggle: () -> Void
    @State private var showReply = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header with profile and name
            HStack(alignment: .top) {
                Image("profile")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 42, height: 42)
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        Text(chat.name)
                            .font(.headline)
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundColor(.blue)
                            .font(.caption)
                    }

                    Text(chat.education)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }

                Spacer()

                Text(timeAgo(from: chat.uploadTime))
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            // Main query text
            Text(chat.title)
                .font(.body)
                .fixedSize(horizontal: false, vertical: true)

            // Divider + Reply bubble
            if let reply = chat.reply, showReply {
                Divider()

                VStack(alignment: .leading, spacing: 8) {
                    // Reply bubble
                    Text(reply.text)
                        .padding()
                        .foregroundColor(.white)
                        .background(
                            RoundedCorner(radius: 16, corners: [.topLeft, .topRight, .bottomLeft])
                                .fill(Color.blue)
                        )

                    // Right-aligned responder info
                    HStack {
                        Spacer()
                        Image("oneteam")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 24, height: 24)
                            .clipShape(Circle())

                        VStack(alignment: .leading, spacing: 2) {
                            Text("One Roadmap")
                                .font(.subheadline)

                            HStack(spacing: 4) {
                                Text("Team")
                                    .font(.caption)
                                    .foregroundColor(.gray)

                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundColor(.blue)
                                    .font(.caption)
                            }
                        }
                    }
                }
            }

            // Likes + Show/Hide Reply Toggle
            HStack {
                Button(action: onLikeToggle) {
                    Image(systemName: isLiked ? "heart.fill" : "heart")
                        .foregroundColor(isLiked ? .red : .gray)
                }

                Text("\(chat.likedByUsers.count)+ लोकांना आवडलं")
                    .font(.subheadline)
                    .foregroundColor(.gray)

                Spacer()

                Button(action: {
                    withAnimation { showReply.toggle() }
                }) {
                    HStack(spacing: 4) {
                        Text(showReply ? "उत्तर लपवा" : "प्रत्युतरे पाहा")
                        Image(systemName: showReply ? "chevron.up" : "chevron.down")
                    }
                    .font(.subheadline)
                    .foregroundColor(.purple)
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: .gray.opacity(0.1), radius: 4, x: 0, y: 2)
    }

    private func timeAgo(from date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "mr_IN")
        formatter.unitsStyle = .full
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

// MARK: - RoundedCorner Shape
struct RoundedCorner: Shape {
    var radius: CGFloat
    var corners: UIRectCorner

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

// MARK: - Preview
#Preview {
    NavigationView {
        ChatView()
    }
}
