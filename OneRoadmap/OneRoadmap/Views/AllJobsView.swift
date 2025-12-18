import SwiftUI

struct AllJobsView: View {
    @StateObject private var viewModel = StoryViewModel()
    @Environment(\.presentationMode) var presentationMode

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // MARK: - Header Content (on top of image)
                ZStack(alignment: .topLeading) {
                    // Background Image
                    Image("all_category_top_image")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxWidth: .infinity)
                        .frame(height: 180)
                        .clipped()

                    VStack(alignment: .leading, spacing: 12) {
                        // Back Button
                        Button(action: {
                            presentationMode.wrappedValue.dismiss()
                        }) {
                            Image(systemName: "arrow.left")
                                .resizable()
                                .frame(width: 20, height: 20)
                                .padding(10)
                                .background(Color.white)
                                .clipShape(Circle())
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                        // Title + Icons
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Today 3.4k+ Jobs")
                                    .font(.system(size: 16))
                                    .foregroundColor(.white)
                                Text("All Over Maharashtra")
                                    .font(.system(size: 16))
                                    .foregroundColor(.white)
                            }

                            Spacer()

                            HStack(spacing: 12) {
                                Image(systemName: "circlecircle.fill")
                                    .foregroundColor(.yellow)
                                    .frame(width: 20, height: 20)

                                Image(systemName: "person.fill")
                                    .foregroundColor(.white)
                                    .frame(width: 20, height: 20)
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    .padding(.top, UIApplication.shared.connectedScenes
                                .compactMap { ($0 as? UIWindowScene)?.windows.first?.safeAreaInsets.top }
                                .first ?? 0)
                }
                .frame(maxWidth: .infinity) // Constrain width
                .frame(height: 180) // Set height separately

                // MARK: - Tabs
                HStack(spacing: 8) {
                    Text("For You")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.white)
                        .cornerRadius(12)

                    Text("All Category")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.black)
                        .cornerRadius(12)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)

                // MARK: - Subtitle
                Text("This All Job Based On Your Education")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.black)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 16)
                    .padding(.top, 12)

                // MARK: - Job List
                LazyVStack(spacing: 16) {
                    ForEach(viewModel.jobItems) { item in
                        RecentItemView(item: item)
                            .frame(maxWidth: .infinity)
                            .padding(.horizontal, 16)
                    }
                }
                .padding(.top, 8)
                .padding(.bottom, 32)
            }
            .frame(maxWidth: .infinity)
            .background(Color(UIColor.systemGroupedBackground))
        }
        .ignoresSafeArea(edges: .top)
        .navigationBarHidden(true)
        .onAppear {
            viewModel.loadJobItems()
        }
    }
}

struct AllJobsView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            AllJobsView()
        }
        .previewDevice("iPhone 14 Pro")
    }
}
