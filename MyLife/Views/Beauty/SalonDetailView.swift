//
//  SalonDetailView.swift
//  MyLife
//

import SwiftUI

struct SalonDetailView: View {
    let salon: Salon
    @EnvironmentObject private var appViewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Image placeholder
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(height: 250)
                        .overlay(
                            Image(systemName: "photo")
                                .font(.largeTitle)
                                .foregroundColor(.gray)
                        )
                    
                    VStack(alignment: .leading, spacing: 16) {
                        // Header with name and favorite button
                        HStack {
                            Text(salon.name)
                                .font(.largeTitle)
                                .bold()
                            
                            Spacer()
                            
                            Button {
                                appViewModel.toggleFavorite(salon.id)
                            } label: {
                                Image(systemName: appViewModel.isFavorite(salon.id) ? "heart.fill" : "heart")
                                    .font(.title2)
                                    .foregroundColor(.pink)
                            }
                        }
                        
                        // Rating
                        HStack {
                            ForEach(0..<5) { i in
                                Image(systemName: i < Int(salon.rating) ? "star.fill" : "star")
                                    .foregroundColor(.yellow)
                            }
                            Text(String(format: "%.1f", salon.rating))
                                .bold()
                            Text("(\(salon.reviewCount) reviews)")
                                .foregroundColor(.gray)
                        }
                        
                        // Address
                        HStack {
                            Image(systemName: "location.fill")
                                .foregroundColor(.pink)
                            Text(salon.address)
                                .font(.subheadline)
                        }
                        
                        // Phone
                        HStack {
                            Image(systemName: "phone.fill")
                                .foregroundColor(.pink)
                            Text(salon.phone)
                                .font(.subheadline)
                        }
                        
                        // Price range
                        HStack {
                            Text("Price Range:")
                                .font(.headline)
                            Text(salon.priceRange.rawValue)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.pink.opacity(0.1))
                                .cornerRadius(4)
                        }
                        
                        // Services
                        VStack(alignment: .leading) {
                            Text("Services")
                                .font(.headline)
                            
                            ForEach(salon.services) { service in
                                HStack {
                                    Text(service.name)
                                    Spacer()
                                    Text("$\(Int(service.price))")
                                        .bold()
                                }
                                .padding(.vertical, 4)
                            }
                        }
                        
                        // Amenities
                        if !salon.amenities.isEmpty {
                            VStack(alignment: .leading) {
                                Text("Amenities")
                                    .font(.headline)
                                
                                HStack {
                                    ForEach(salon.amenities, id: \.self) { amenity in
                                        Text(amenity)
                                            .font(.caption)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 6)
                                            .background(Color.gray.opacity(0.1))
                                            .cornerRadius(12)
                                    }
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Back") {
                        dismiss()
                    }
                }
            }
        }
    }
}
