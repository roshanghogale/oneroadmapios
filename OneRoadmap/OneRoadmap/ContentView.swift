//
//  ContentView.swift
//  OneRoadmap
//
//  Created by chetan sapkal on 09/06/25.
//

import SwiftUI

struct ContentView: View {
    @AppStorage("isLoggedIn") private var isLoggedIn: Bool = false
    @AppStorage("isDataSaved") private var isDataSaved: Bool = false
    @State private var selectedTab: Int = 0
    
    var body: some View {
        if isLoggedIn && isDataSaved {
            MainView(selectedTab: $selectedTab)
                .onOpenURL { url in
                    if url.scheme == "myapp" && url.host == "profile" {
                        selectedTab = 4
                    }
                }
        } else {
            LoginView()
        }
    }
}

#Preview {
    ContentView()
}
