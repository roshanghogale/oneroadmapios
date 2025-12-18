import SwiftUI

struct MyQueriesView: View {
    @StateObject var viewModel = ChatViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("All Queries")
                    .font(.title2)
                    .bold()
                    .padding(.horizontal)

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
            .padding(.top)
        }
        .onAppear {
            viewModel.fetchChats()
        }
    }
}
