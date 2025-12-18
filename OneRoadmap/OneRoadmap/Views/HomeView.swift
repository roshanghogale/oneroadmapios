import SwiftUI
import SwiftUICore

struct HomeView: View {
    @StateObject private var viewModel = StoryViewModel()
    @State private var isShowingStoryViewer = false
    @State private var currentStoryIndex = 0
    @StateObject private var carouselTimer = CarouselTimerManager()
    @AppStorage("userName") private var userName: String = "Guest"
    @State private var dragOffset: CGFloat = 0

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Header section
                HStack {
                    Image(systemName: "person.circle")
                        .resizable()
                        .frame(width: 50, height: 50)
                        .foregroundColor(.gray)
                        .padding(.leading, 16)
                    VStack(alignment: .leading) {
                        Text("Hello,")
                            .font(.system(size: 18))
                            .foregroundColor(.gray)
                        Text(userName.split(separator: " ").first ?? "Guest")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.black)
                    }
                    .padding(.leading, 8)
                    Spacer()
                    Button(action: {}) {
                        Image(systemName: "bookmark")
                            .foregroundColor(.black)
                            .frame(width: 20, height: 20)
                    }
                    .padding(12)
                    .overlay(
                        Circle()
                            .stroke(Color.gray, lineWidth: 1)
                    )
                    .padding(.trailing, 8)
                    Button(action: {}) {
                        Image(systemName: "bell")
                            .foregroundColor(.black)
                            .frame(width: 20, height: 20)
                    }
                    .padding(12)
                    .overlay(
                        Circle()
                            .stroke(Color.gray, lineWidth: 1)
                    )
                    .padding(.trailing, 16)
                }
                .padding(.top, 16)
                
                // Story Recycler
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: 16) {
                        ForEach(viewModel.stories.indices, id: \.self) { index in
                            StoryPreview(story: viewModel.stories[index])
                                .onTapGesture {
                                    currentStoryIndex = index
                                    isShowingStoryViewer = true
                                }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
                .frame(height: 140)
                
                // Carousel
                GeometryReader { geometry in
                    ZStack {
                        ForEach(0..<4) { index in
                            Image("image1")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: geometry.size.width, height: 250)
                                .cornerRadius(8)
                                .clipped()
                                .offset(x: CGFloat(index - carouselTimer.currentIndex) * geometry.size.width + dragOffset)
                                .opacity(index == carouselTimer.currentIndex ? 1.0 : 0.0)
                        }
                    }
                    .frame(width: geometry.size.width, height: 250)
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
                .frame(height: 250)
                .padding(.horizontal, 16)
                .background(Color.blue.opacity(0.1))
                
                // Job Categories
                HStack(spacing: 8) {
                    NavigationLink(destination: AllBankJobsView(mainCategory: "bank")) {
                        JobCardView(
                            icon: "dollar_bank",
                            background: "bank_job_background",
                            postCount: "654 +",
                            title: "Bank Job"
                        )
                    }
                    NavigationLink(destination: AllBankJobsView(mainCategory: "private")) {
                        JobCardView(
                            icon: "office_bag",
                            background: "private_job_background",
                            postCount: "705 +",
                            title: "Private Job"
                        )
                    }
                    NavigationLink(destination: AllBankJobsView(mainCategory: "govt")) {
                        JobCardView(
                            icon: "india",
                            background: "govt_job_background",
                            postCount: "454 +",
                            title: "Govt. Job"
                        )
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 6)
                
                // Result & Hall Ticket
                NavigationLink(destination: ResultHallTicketView()) {
                    Image("result_hallticket_background")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: UIScreen.main.bounds.width - 48, height: 86)
                        .cornerRadius(8)
                        .clipped()
                        .padding(.horizontal, 24)
                        .padding(.top, 0)
                }
                
                // Recently Opened Items
                VStack(spacing: 8) {
                    HStack {
                        Text("You Recently Opened")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.black)
                        Spacer()
                        Text("See All")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.purple)
                    }
                    .padding(.horizontal, 16)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        LazyHStack(spacing: 16) {
                            ForEach(viewModel.recentlyOpenedItems.prefix(4)) { item in
                                RecentlyOpenedItemView(item: item)
                                    .frame(width: 300, height: 160)
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    .frame(height: 160)
                }
                .padding(.bottom, 24)
                .background(Color(red: 242/255, green: 240/255, blue: 255/255))
                
                // Recent Posts
                VStack(spacing: 8) {
                    HStack {
                        Text("Recent Posts")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.black)
                        Spacer()
                        Text("See All")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.purple)
                    }
                    .padding(.horizontal, 16)
                    
                    LazyVStack(spacing: 8) {
                        ForEach(viewModel.recentItems.prefix(4)) { item in
                            if let jobId = item.id, !jobId.isEmpty {
                                NavigationLink(destination: JobDetailsView(jobId: jobId)) {
                                    RecentItemView(item: item)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
                    
                    // Career Roadmap Items
                    HStack {
                        Text("Latest Career Shorts")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.black)
                        Spacer()
                        Text("See All")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.purple)
                    }
                    .padding(.horizontal, 16)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        LazyHStack(spacing: 16) {
                            ForEach(viewModel.careerRoadmapItems) { item in
                                CareerRoadmapItemView(item: item)
                                    .frame(width: 160, height: 170)
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    .frame(height: 170)
                    .padding(.bottom, 32)
                    
                    // Current Affairs Items
                    HStack {
                        Text("Daily Current Affairs")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.black)
                        Spacer()
                        Text("See All")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.purple)
                    }
                    .padding(.horizontal, 16)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        LazyHStack(spacing: 16) {
                            ForEach(viewModel.currentAffairsItems) { item in
                                CurrentAffairsItemView(item: item)
                                    .frame(width: 130)
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    .frame(height: 250)
                    .padding(.bottom, 32)
                    
                    // Student Updates Items
                    HStack {
                        Text("Daily Student Updates")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.black)
                        Spacer()
                        Text("See All")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.purple)
                    }
                    .padding(.horizontal, 16)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        LazyHStack(spacing: 16) {
                            ForEach(viewModel.studentUpdateItems) { item in
                                StudentUpdateItemView(item: item)
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    .padding(.bottom, 32)
                    
                    // Police Free Material
                    FreeMaterialSectionView(
                        title: "पोलीस & इतर डिफेन्स भरती",
                        subtitle: "Free स्टडी मटेरियल",
                        subtitleColor: Color(hex: "#4B3EFA"),
                        borderColor: Color(hex: "#4B3EFA"),
                        seeAllAction: {
                            // TODO: Implement navigation to see all
                        },
                        items: viewModel.studentUpdateItems
                    )
                    
                    // Govt Free Material
                    FreeMaterialSectionView(
                        title: "सरकारी नोकरी",
                        subtitle: "Free स्टडी मटेरियल",
                        subtitleColor: Color(hex: "#007000"),
                        borderColor: Color(hex: "#007000"),
                        seeAllAction: {
                            // TODO: Implement navigation to see all
                        },
                        items: viewModel.studentUpdateItems
                    )
                    
                    // Bank Free Material
                    FreeMaterialSectionView(
                        title: "बँकिंग नोकरी",
                        subtitle: "Free स्टडी मटेरियल",
                        subtitleColor: Color(hex: "#B35300"),
                        borderColor: Color(hex: "#B35300"),
                        seeAllAction: {
                            // TODO: Implement navigation to see all
                        },
                        items: viewModel.studentUpdateItems
                    )
                    
                    // Private Free Material
                    FreeMaterialSectionView(
                        title: "खाजगी नोकरी",
                        subtitle: "Free स्टडी मटेरियल",
                        subtitleColor: Color(hex: "#0086B3"),
                        borderColor: Color(hex: "#0086B3"),
                        seeAllAction: {
                            // TODO: Implement navigation to see all
                        },
                        items: viewModel.studentUpdateItems
                    )

                    // Tags View at the bottom
                    TagsView()
                }
                .background(Color(red: 242/255, green: 240/255, blue: 255/255))
            }
        }
        .fullScreenCover(isPresented: $isShowingStoryViewer) {
            StoryViewer(stories: viewModel.stories, initialIndex: currentStoryIndex)
        }
        .onAppear {
            viewModel.loadStories()
            viewModel.loadRecentItems()
            viewModel.loadRecentlyOpenedItems()
            viewModel.loadCareerRoadmapItems()
            viewModel.loadCurrentAffairsItems()
            viewModel.loadStudentUpdateItems()
            carouselTimer.start()
        }
        .onDisappear {
            carouselTimer.stop()
        }
    }
}

struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            HomeView()
        }
        .previewDevice("iPhone 14 Pro")
    }
}
