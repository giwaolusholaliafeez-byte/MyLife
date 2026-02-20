//
//  ContentView.swift
//  MyLife - Main Tab View
//

import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    @EnvironmentObject private var appViewModel: AppViewModel
    @EnvironmentObject private var locationManager: LocationManager
    
    var body: some View {
        TabView(selection: $selectedTab) {
            BeautyView()
                .tabItem {
                    Label("Beauty", systemImage: "sparkles")
                }
                .tag(0)
            
            HealthView()
                .tabItem {
                    Label("Health", systemImage: "heart.fill")
                }
                .tag(1)
            
            StudyView()
                .tabItem {
                    Label("Study", systemImage: "book.fill")
                }
                .tag(2)
            
            InsightsView()
                .tabItem {
                    Label("Insights", systemImage: "chart.line.uptrend.xyaxis")
                }
                .tag(3)
        }
        .accentColor(Theme.primary)
        .onAppear {
            // Set tab bar appearance
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor(Theme.surface)
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}
