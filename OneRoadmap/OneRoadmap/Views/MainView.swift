import SwiftUI

struct MainView: View {
    @Binding var selectedTab: Int
    
    var body: some View {
        ZStack {
            // Content
            TabView(selection: $selectedTab) {
                NavigationStack {
                        HomeView()
                    }
                    .tabItem { Label("Home", systemImage: "house") }
                    .tag(0)
                
                ChatView()
                    .tabItem {
                        Label("Chat", systemImage: "message")
                    }
                    .tag(1)
                
                MainFragmentView()
                    .tabItem {
                        Label("Main", systemImage: "star")
                    }
                    .tag(2)
                
                AllJobsView()
                    .tabItem {
                        Label("All Jobs", systemImage: "briefcase")
                    }
                    .tag(3)
                
                ShortsView()
                    .tabItem {
                        Label("Shorts", systemImage: "film")
                    }
                    .tag(4)
            }
            .tint(.black)
            .accentColor(.black)
            .background(.white)
            // Remove default safe area padding from TabView
            .edgesIgnoringSafeArea(.bottom)
            
            // Optional: Add a custom bottom margin spacer if needed
            Color.clear
                .frame(height: 0)
                .overlay(
                    GeometryReader { geometry in
                        Color.clear
                            .preference(key: ViewHeightKey.self, value: geometry.size.height)
                    }
                )
        }
        .onPreferenceChange(ViewHeightKey.self) { height in
            // This can be used to adjust layout dynamically if needed
        }
    }
}

// Preference Key to handle height if dynamic adjustment is needed
struct ViewHeightKey: PreferenceKey {
    static var defaultValue: CGFloat? = nil
    static func reduce(value: inout CGFloat?, nextValue: () -> CGFloat?) {
        value = value ?? nextValue()
    }
}

//struct ChatView: View {
//    var body: some View {
//        Text("Chat Fragment")
//            .font(.largeTitle)
//    }
//}

struct ResultHallTicketView: View {
    var body: some View {
        VStack {
            Text("Results & Hall Tickets")
                .font(.largeTitle)
                .padding()
            Spacer()
        }
        .navigationTitle("Results & Hall Tickets")
    }
}

struct MainView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            MainView(selectedTab: .constant(0))
        }
    }
}
