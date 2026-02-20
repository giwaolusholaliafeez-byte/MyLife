//
//  BeautyView.swift
//  MyLife
//

import SwiftUI

struct BeautyView: View {
    @EnvironmentObject private var appViewModel: AppViewModel
    @EnvironmentObject private var locationManager: LocationManager
    @State private var searchText = ""
    @State private var selectedFilter: FilterType = .all
    @State private var showingMap = false
    @State private var selectedSalon: Salon?
    @State private var showingFilters = false
    
    enum FilterType: String, CaseIterable {
        case all = "All"
        case rating = "Top Rated"
        case nearby = "Nearby"
        case favorite = "Favorites"
    }
    
    let salons = Salon.sampleSalons
    
    var filteredSalons: [Salon] {
        var filtered = salons
        
        if !searchText.isEmpty {
            filtered = filtered.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.address.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        switch selectedFilter {
        case .rating:
            filtered = filtered.filter { $0.rating >= 4.5 }
        case .favorite:
            filtered = filtered.filter { appViewModel.isFavorite($0.id) }
        default:
            break
        }
        
        return filtered.sorted { $0.rating > $1.rating }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(.systemBackground)
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Location status
                    if locationManager.locationStatus != "Authorized" {
                        HStack {
                            Image(systemName: "location.slash")
                                .foregroundColor(.orange)
                            Text(locationManager.locationStatus)
                                .font(.caption)
                            Spacer()
                            Button("Allow") {
                                locationManager.requestLocation()
                            }
                            .font(.caption)
                            .foregroundColor(.blue)
                        }
                        .padding()
                        .background(Color.orange.opacity(0.1))
                    }
                    
                    // Search bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.gray)
                        TextField("Search salons...", text: $searchText)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                        
                        Button(action: { showingFilters.toggle() }) {
                            Image(systemName: "slider.horizontal.3")
                                .foregroundColor(.pink)
                        }
                        
                        Button(action: { showingMap.toggle() }) {
                            Image(systemName: showingMap ? "list.bullet" : "map")
                                .foregroundColor(.pink)
                        }
                    }
                    .padding()
                    
                    // Filter chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(FilterType.allCases, id: \.self) { filter in
                                FilterChip(
                                    title: filter.rawValue,
                                    isSelected: selectedFilter == filter,
                                    action: { selectedFilter = filter }
                                )
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.bottom, 8)
                    
                    if showingMap {
                        // Simple map placeholder
                        ZStack {
                            Color.gray.opacity(0.2)
                            VStack {
                                Image(systemName: "map")
                                    .font(.largeTitle)
                                    .foregroundColor(.pink)
                                Text("Map View")
                                    .font(.headline)
                                    .foregroundColor(.pink)
                                Text("\(filteredSalons.count) salons found")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        // List view
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(filteredSalons) { salon in
                                    SalonCard(salon: salon)
                                        .onTapGesture {
                                            selectedSalon = salon
                                        }
                                }
                            }
                            .padding()
                        }
                    }
                }
            }
            .navigationTitle("Find Salons")
            .sheet(isPresented: $showingFilters) {
                FilterView()
            }
            .sheet(item: $selectedSalon) { salon in
                SalonDetailView(salon: salon)
            }
        }
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.pink : Color.gray.opacity(0.1))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(16)
        }
    }
}

struct FilterView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            Form {
                Section("Price Range") {
                    Text("All Prices")
                }
                Section("Amenities") {
                    Text("WiFi, Parking, etc.")
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

struct SalonCard: View {
    let salon: Salon
    @EnvironmentObject private var appViewModel: AppViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Image placeholder
            Rectangle()
                .fill(Color.gray.opacity(0.2))
                .frame(height: 150)
                .overlay(
                    Image(systemName: "photo")
                        .font(.largeTitle)
                        .foregroundColor(.gray)
                )
                .cornerRadius(8)
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(salon.name)
                        .font(.headline)
                    
                    HStack {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                            .font(.caption)
                        Text(String(format: "%.1f", salon.rating))
                            .font(.caption)
                            .bold()
                        Text("(\(salon.reviewCount))")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    
                    HStack {
                        Image(systemName: "mappin.circle")
                            .font(.caption)
                        Text(salon.address)
                            .font(.caption)
                            .foregroundColor(.gray)
                            .lineLimit(1)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Button {
                        appViewModel.toggleFavorite(salon.id)
                    } label: {
                        Image(systemName: appViewModel.isFavorite(salon.id) ? "heart.fill" : "heart")
                            .foregroundColor(.pink)
                    }
                    
                    Text(salon.priceRange.rawValue)
                        .font(.caption)
                        .padding(4)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(4)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}
