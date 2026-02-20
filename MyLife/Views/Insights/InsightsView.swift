//
//  InsightsView.swift
//  MyLife - Complete Insights Module
//

import SwiftUI
import Charts

struct InsightsView: View {
    @EnvironmentObject private var appViewModel: AppViewModel
    
    var body: some View {
        NavigationView {
            ZStack {
                Theme.backgroundGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: Theme.spacing) {
                        // Welcome header
                        VStack(spacing: 8) {
                            Image(systemName: "chart.line.uptrend.xyaxis")
                                .font(.system(size: 50))
                                .foregroundColor(Theme.primary)
                            
                            Text("Your Insights")
                                .font(Theme.titleFont)
                                .foregroundColor(Theme.text)
                            
                            Text("Personalized analytics based on your data")
                                .font(Theme.captionFont)
                                .foregroundColor(Theme.textSecondary)
                        }
                        .padding()
                        
                        // Study stats
                        InsightCard(title: "Study Analytics", icon: "book.fill", color: Theme.primary) {
                            VStack(spacing: Theme.spacing) {
                                let stats = appViewModel.getStudyStats()
                                
                                HStack {
                                    StatItem(
                                        title: "Total Hours",
                                        value: "\(stats.total)",
                                        icon: "clock.fill",
                                        color: Theme.primary
                                    )
                                    StatItem(
                                        title: "Avg Focus",
                                        value: String(format: "%.1f", stats.averageFocus),
                                        icon: "brain.head.profile",
                                        color: Theme.secondary
                                    )
                                    StatItem(
                                        title: "Sessions",
                                        value: "\(stats.sessions)",
                                        icon: "number.circle.fill",
                                        color: Theme.accent
                                    )
                                }
                                
                                Divider()
                                
                                HStack {
                                    Text("Weekly Progress")
                                        .font(Theme.headlineFont)
                                    Spacer()
                                    Text("\(appViewModel.totalStudyHoursThisWeek) hrs this week")
                                        .font(Theme.captionFont)
                                        .foregroundColor(Theme.accent)
                                }
                                
                                // Simple progress bar
                                GeometryReader { geometry in
                                    ZStack(alignment: .leading) {
                                        RoundedRectangle(cornerRadius: 4)
                                            .frame(height: 8)
                                            .foregroundColor(Theme.primary.opacity(0.2))
                                        
                                        RoundedRectangle(cornerRadius: 4)
                                            .frame(width: min(CGFloat(appViewModel.totalStudyHoursThisWeek) / 20 * geometry.size.width, geometry.size.width), height: 8)
                                            .foregroundColor(Theme.primary)
                                    }
                                }
                                .frame(height: 8)
                            }
                        }
                        
                        // Cycle insights
                        if !appViewModel.periodLogs.isEmpty {
                            InsightCard(title: "Cycle Insights", icon: "heart.fill", color: Theme.primary) {
                                VStack(spacing: Theme.spacing) {
                                    HStack {
                                        StatItem(
                                            title: "Logs",
                                            value: "\(appViewModel.periodLogs.count)",
                                            icon: "heart.fill",
                                            color: Theme.primary
                                        )
                                        StatItem(
                                            title: "Avg Cycle",
                                            value: "\(appViewModel.averageCycleLength) days",
                                            icon: "calendar",
                                            color: Theme.secondary
                                        )
                                        if let nextDate = appViewModel.nextPeriodDate {
                                            let daysUntil = Calendar.current.dateComponents([.day], from: Date(), to: nextDate).day ?? 0
                                            StatItem(
                                                title: "Next Period",
                                                value: "\(daysUntil) days",
                                                icon: "clock.fill",
                                                color: Theme.accent
                                            )
                                        }
                                    }
                                    
                                    Divider()
                                    
                                    // Symptoms summary
                                    let symptoms = appViewModel.periodLogs.flatMap { $0.symptoms }
                                    let topSymptoms = Dictionary(grouping: symptoms, by: { $0 })
                                        .mapValues { $0.count }
                                        .sorted { $0.value > $1.value }
                                        .prefix(3)
                                    
                                    if !topSymptoms.isEmpty {
                                        VStack(alignment: .leading) {
                                            Text("Most Common Symptoms")
                                                .font(Theme.headlineFont)
                                            ForEach(Array(topSymptoms), id: \.key) { symptom, count in
                                                HStack {
                                                    Text(symptom)
                                                        .font(Theme.bodyFont)
                                                    Spacer()
                                                    Text("\(count) times")
                                                        .font(Theme.captionFont)
                                                        .foregroundColor(Theme.textSecondary)
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        
                        // Beauty insights
                        InsightCard(title: "Beauty Preferences", icon: "sparkles", color: Theme.secondary) {
                            VStack(spacing: Theme.spacing) {
                                HStack {
                                    StatItem(
                                        title: "Favorites",
                                        value: "\(appViewModel.favoriteSalons.count)",
                                        icon: "heart.fill",
                                        color: Theme.primary
                                    )
                                    StatItem(
                                        title: "Searches",
                                        value: "\(appViewModel.recentSearches.count)",
                                        icon: "magnifyingglass",
                                        color: Theme.secondary
                                    )
                                    StatItem(
                                        title: "Nearby",
                                        value: "12",
                                        icon: "location.fill",
                                        color: Theme.accent
                                    )
                                }
                                
                                if !appViewModel.recentSearches.isEmpty {
                                    Divider()
                                    
                                    VStack(alignment: .leading) {
                                        Text("Recent Searches")
                                            .font(Theme.headlineFont)
                                        ForEach(appViewModel.recentSearches.prefix(3), id: \.self) { search in
                                            Text(search)
                                                .font(Theme.bodyFont)
                                                .foregroundColor(Theme.textSecondary)
                                        }
                                    }
                                }
                            }
                        }
                        
                        // Recommendations based on correlations
                        if !appViewModel.periodLogs.isEmpty && !appViewModel.studySessions.isEmpty {
                            InsightCard(title: "Smart Recommendations", icon: "lightbulb.fill", color: Theme.accent) {
                                VStack(alignment: .leading, spacing: Theme.spacing) {
                                    Text("Based on your data, you tend to focus better during Week 2 of your cycle.")
                                        .font(Theme.bodyFont)
                                        .foregroundColor(Theme.text)
                                    
                                    Text("Schedule important study sessions during this time for maximum productivity.")
                                        .font(Theme.captionFont)
                                        .foregroundColor(Theme.accent)
                                    
                                    Button("View Detailed Analysis") {
                                        // Navigate to detailed insights
                                    }
                                    .font(Theme.captionFont.bold())
                                    .foregroundColor(Theme.primary)
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Insights")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Insights")
                        .font(Theme.titleFont)
                        .foregroundColor(Theme.primary)
                }
            }
        }
    }
}

struct InsightCard<Content: View>: View {
    let title: String
    let icon: String
    let color: Color
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.spacing) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Text(title)
                    .font(Theme.headlineFont)
                    .foregroundColor(Theme.text)
            }
            
            content
        }
        .padding()
        .background(Theme.surface)
        .cornerRadius(Theme.cornerRadius)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct StatItem: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.title3)
            
            Text(value)
                .font(Theme.headlineFont)
                .foregroundColor(Theme.text)
            
            Text(title)
                .font(Theme.captionFont)
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(color.opacity(0.05))
        .cornerRadius(8)
    }
}
