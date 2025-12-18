import SwiftUI
import Firebase
import SDWebImageSwiftUI
import FirebaseFirestore

struct MainFragmentView: View {
    let carouselItems = [
        CarouselItemModel(imageName: "image1"),
        CarouselItemModel(imageName: "image1"),
        CarouselItemModel(imageName: "image1"),
        CarouselItemModel(imageName: "image1")
    ]

    let filters = ["बी कॉम", "बीबीए", "श्व्वी"]
    @State private var selectedCategory = "Education"
    let categories = ["Education", "Commerce", "Science", "Arts"]

    @StateObject private var viewModel = CareerRoadmapsViewModel()
    @StateObject private var storyViewModel = StoryViewModel()
    @State private var visibleItemCount = 4
    @State private var dragOffset: CGFloat = 0
    @StateObject private var carouselTimer = CarouselTimerManager()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {

                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Career Roadmap")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)

                        Text("Find the right roadmap for your career")
                            .font(.subheadline)
                            .foregroundColor(.white)
                    }
                    Spacer()
                    Image("logo")
                        .resizable()
                        .frame(width: 40, height: 40)
                        .padding(.top, 4)
                }
                .padding(.horizontal)
                .padding(.top)

                CarouselView(items: carouselItems)

                Text("All Career Roadmaps")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal)
                    .padding(.top, 4)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(filters, id: \.self) { filter in
                            Text(filter)
                                .font(.subheadline)
                                .foregroundColor(.black)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(Color.white)
                                .cornerRadius(20)
                        }

                        Menu {
                            ForEach(categories, id: \.self) { category in
                                Button(action: {
                                    selectedCategory = category
                                }) {
                                    Text(category)
                                }
                            }
                        } label: {
                            HStack {
                                Text(selectedCategory)
                                    .foregroundColor(.white)
                                Image(systemName: "chevron.down")
                                    .foregroundColor(.white)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Color.purple)
                            .cornerRadius(20)
                        }
                    }
                    .padding(.horizontal)
                }

                if viewModel.roadmaps.isEmpty {
                    ProgressView("Loading...")
                        .padding()
                } else {
                    VStack(spacing: 12) {
                        ForEach(Array(viewModel.roadmaps.prefix(visibleItemCount).enumerated()), id: \.element.id) { index, roadmap in
                            CareerCardViews(roadmap: roadmap, index: index)
                        }

                        if visibleItemCount < viewModel.roadmaps.count {
                            Button(action: {
                                visibleItemCount += 4
                            }) {
                                Text("Load More")
                                    .foregroundColor(.black)
                                    .padding(.horizontal, 24)
                                    .padding(.vertical, 10)
                                    .background(Color.white)
                                    .cornerRadius(20)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.top, 10)
                            .padding(.bottom, 30)
                            .padding(.horizontal)
                        }
                        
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
                        
                        // Career Roadmap Items
                        HStack {
                            Text("Latest Career Shorts")
                                .font(.system(size: 24, weight: .medium))
                                .foregroundColor(.white)
                            Spacer()
                            Text("See All")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.purple)
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 16)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            LazyHStack(spacing: 16) {
                                ForEach(storyViewModel.careerRoadmapItems) { item in
                                    CareerRoadmapItemView(item: item)
                                        .frame(width: 160, height: 170)
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                        .frame(height: 170)
                        .padding(.bottom, 32)
                        .padding(.top, 16)
                    }
                    .padding(.top, 8)
                }
            }
        }
        .background(
            LinearGradient(
                gradient: Gradient(stops: [
                    .init(color: Color(red: 36/255, green: 0/255, blue: 70/255), location: 0.0),
                    .init(color: .black, location: 0.4)
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
        .onAppear {
            carouselTimer.start()
            storyViewModel.loadCareerRoadmapItems()
        }
        .onDisappear {
            carouselTimer.stop()
        }
    }
}

#Preview {
    MainFragmentView()
}

struct CarouselItemModel: Identifiable {
    let id = UUID()
    let imageName: String
}

struct CarouselView: View {
    let items: [CarouselItemModel]
    let itemWidth: CGFloat = 280
    let itemSpacing: CGFloat = 8

    var body: some View {
        GeometryReader { outerProxy in
            let screenMidX = outerProxy.size.width / 2

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: itemSpacing) {
                    ForEach(items) { item in
                        GeometryReader { geo in
                            let midX = geo.frame(in: .global).midX
                            let distance = abs(screenMidX - midX)
                            let scale = max(0.9, 1 - (distance / screenMidX) * 0.2)

                            Image(item.imageName)
                                .resizable()
                                .aspectRatio(16/9, contentMode: .fill)
                                .frame(width: itemWidth, height: itemWidth * 9 / 16)
                                .clipped()
                                .cornerRadius(12)
                                .scaleEffect(scale)
                                .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
                                .animation(.easeInOut(duration: 0.3), value: scale)
                        }
                        .frame(width: itemWidth, height: itemWidth * 9 / 16)
                    }
                }
                .padding(.horizontal, (outerProxy.size.width - itemWidth) / 2)
                .padding(.bottom, 0)
            }
        }
        .frame(height: 170)
    }
}

struct CareerCardViews: View {
    let roadmap: CareerRoadmaps
    let index: Int

    let gradients: [[Color]] = [
        [.blue.opacity(0.2), .purple.opacity(0.2)],
        [.orange.opacity(0.2), .green.opacity(0.2)],
        [.green.opacity(0.2), .pink.opacity(0.2)],
        [.purple.opacity(0.2), .pink.opacity(0.2)],
        [.red.opacity(0.2), .blue.opacity(0.2)]
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                WebImage(url: URL(string: roadmap.imageUrl))
                    .resizable()
                    .frame(width: 40, height: 40)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .padding(.trailing, 8)

                VStack(alignment: .leading, spacing: 4) {
                    Text(roadmap.title)
                        .font(.headline)
                        .foregroundColor(.white)

                    Text(roadmap.educationCategory.capitalized)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }

                Spacer()
            }

            Divider().background(Color.white.opacity(0.3))

            HStack {
                Button(action: {
                    let urlString = "https://wa.me/?text=Check%20out%20this%20career%20roadmap:%20\(roadmap.pdfUrl)"
                    if let url = URL(string: urlString) {
                        UIApplication.shared.open(url)
                    }
                }) {
                    HStack(spacing: 4) {
                        Image("whatsapp")
                            .resizable()
                            .frame(width: 20, height: 20)
                        Text("Share Family")
                            .font(.subheadline)
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(10)
                }

                Spacer()

                Link(destination: URL(string: roadmap.pdfUrl)!) {
                    Text("Open PDF")
                        .font(.subheadline)
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.purple)
                        .cornerRadius(12)
                }
            }
        }
        .padding()
        .background(
            LinearGradient(colors: gradients[index % gradients.count], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .cornerRadius(20)
        .padding(.horizontal)
    }
}
