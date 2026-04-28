//
//  ContentView.swift
//  126SkillMap
//
//  Created by Mind Sou on 4/11/26.
//

import SwiftUI

struct ContentView: View {
    @AppStorage("skillmap_onboarding_complete") private var hasCompletedOnboarding = false

    @StateObject private var viewModel = SkillMapViewModel()
    @State private var selectedTab = 0

    var body: some View {
        Group {
            if hasCompletedOnboarding {
                mainTabView
            } else {
                OnboardingView {
                    hasCompletedOnboarding = true
                }
            }
        }
    }

    private var mainTabView: some View {
        TabView(selection: $selectedTab) {
            HomeView(viewModel: viewModel, selectedTab: $selectedTab)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)

            SkillsListView(viewModel: viewModel)
                .tabItem {
                    Label("Skills", systemImage: "list.bullet")
                }
                .tag(1)

            LearningView(viewModel: viewModel)
                .tabItem {
                    Label("Learning", systemImage: "book.fill")
                }
                .tag(2)

            StatsView(viewModel: viewModel)
                .tabItem {
                    Label("Statistics", systemImage: "chart.bar.fill")
                }
                .tag(3)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(4)
        }
        .onAppear {
            SkillMapStyle.configureTabBarAppearance()
            viewModel.loadFromUserDefaults()
        }
        .tint(.skillActive)
    }
}

#Preview {
    ContentView()
}
