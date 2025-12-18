import SwiftUI

struct AllBankJobsView: View {
    let mainCategory: String
    @State private var dragOffset: CGFloat = 0
    @StateObject private var carouselTimer = CarouselTimerManager()
    @State private var selectedFilter: String? = nil
    
    @State private var selectedEducationCategory = "Education"
    let educationCategories = ["Education", "Commerce", "Science", "Arts"]
    
    @StateObject private var viewModel = StoryViewModel()
    
    var subCategoryFilters: [String] {
        switch mainCategory.lowercased() {
        case "govt":
            return ["Maha Govt", "Central Govt"]
        case "private":
            return ["Work Home", "Regular Job"]
        case "bank":
            return ["Private Bank", "Govt Bank"]
        default:
            return []
        }
    }
    
    var mainTitle: String {
        switch mainCategory.lowercased() {
        case "bank":
            return "All Banking Jobs"
        case "govt":
            return "All Government Jobs"
        case "private":
            return "All Private Jobs"
        default:
            return "All \(mainCategory.capitalized) Jobs"
        }
    }


    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {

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
                            .onChanged { gesture in dragOffset = gesture.translation.width }
                            .onEnded { _ in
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

                Text(mainTitle)
                    .font(.title.bold())
                    .padding(.horizontal)
                    .padding(.top, 8)

                // Filter Bar
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        // Bank Subcategory Chips
                        ForEach(subCategoryFilters, id: \.self) { filter in
                            Text(filter)
                                .font(.subheadline)
                                .foregroundColor(selectedFilter == filter ? .white : .black)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(selectedFilter == filter ? Color.blue : Color.white)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(Color.gray, lineWidth: 1)
                                )
                                .cornerRadius(20)
                                .onTapGesture {
                                    if selectedFilter == filter {
                                        // Toggle off → reload bank category
                                        selectedFilter = nil
                                        viewModel.applyMainCategoryFilter(mainCategory: mainCategory)
                                    } else {
                                        selectedFilter = filter
                                        viewModel.applySubCategoryFilter(subCategory: filter.lowercased().replacingOccurrences(of: " ", with: "-"), mainCategory: mainCategory)
                                    }
                                }
                        }

                        // Education Category Dropdown (totally separate)
                        Menu {
                            ForEach(educationCategories, id: \.self) { category in
                                Button(action: {
                                    selectedEducationCategory = category
                                    selectedFilter = nil // optional: deactivate bank filters
                                    viewModel.applyMainCategoryFilter(mainCategory: category.lowercased())
                                }) {
                                    Text(category)
                                }
                            }
                        } label: {
                            HStack {
                                Text(selectedEducationCategory)
                                    .foregroundColor(.white)
                                Image(systemName: "chevron.down")
                                    .foregroundColor(.white)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                selectedEducationCategory == "Education"
                                ? Color(red: 7/255, green: 105/255, blue: 95/255)
                                : Color.purple
                            )
                            .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal)
                }

                // Recent Posts
                LazyVStack(spacing: 16) {
                    ForEach(viewModel.recentItems.prefix(4)) { item in
                        RecentItemView(item: item)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 32)
            }
        }
        .navigationTitle(mainTitle)
        .onAppear {
            carouselTimer.start()
            viewModel.loadJobItemsIfNeeded {
                    viewModel.applyMainCategoryFilter(mainCategory: mainCategory)
            }
        }
        .onDisappear {
            carouselTimer.stop()
        }
    }
}


#Preview {
    AllBankJobsView(mainCategory: "govt")
}

