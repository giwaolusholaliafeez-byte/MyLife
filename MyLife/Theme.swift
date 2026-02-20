//
//  Theme.swift
//  MyLife - Mature Color Theme
//

import SwiftUI

struct Theme {
    // MARK: - Colors
    static let primary = Color(hex: "8B5A7E")      // Deep Mauve
    static let secondary = Color(hex: "9B8B9F")    // Dusty Lavender
    static let accent = Color(hex: "C97C5D")       // Terracotta
    static let background = Color(hex: "FDF5F0")   // Warm White
    static let surface = Color(hex: "FFFFFF")      // Pure White
    static let text = Color(hex: "2D2A2E")         // Deep Charcoal
    static let textSecondary = Color(hex: "6B5E62") // Warm Gray
    static let success = Color(hex: "7B9E7B")      // Sage Green
    static let warning = Color(hex: "E6B89C")      // Peach
    static let error = Color(hex: "C97C7C")        // Dusty Rose
    
    // MARK: - Gradients
    static let primaryGradient = LinearGradient(
        colors: [primary, secondary],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let backgroundGradient = LinearGradient(
        colors: [background, Color.white],
        startPoint: .top,
        endPoint: .bottom
    )
    
    // MARK: - Typography
    static let titleFont = Font.custom("Georgia", size: 28, relativeTo: .title)
    static let headlineFont = Font.custom("Georgia", size: 20, relativeTo: .headline)
    static let bodyFont = Font.custom("Avenir Next", size: 16, relativeTo: .body)
    static let captionFont = Font.custom("Avenir Next", size: 12, relativeTo: .caption)
    
    // MARK: - Spacing
    static let spacing: CGFloat = 16
    static let padding: CGFloat = 20
    static let cornerRadius: CGFloat = 12
    
    // MARK: - Shadows
    static let shadow: some View = {
        Color.black.opacity(0.05)
            .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
    }()
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Custom View Modifiers
struct PrimaryButtonStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(Theme.bodyFont.bold())
            .foregroundColor(.white)
            .padding(.horizontal, Theme.padding)
            .padding(.vertical, Theme.spacing)
            .background(Theme.primary)
            .cornerRadius(Theme.cornerRadius)
            .shadow(color: Theme.primary.opacity(0.3), radius: 5, x: 0, y: 2)
    }
}

struct CardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(Theme.padding)
            .background(Theme.surface)
            .cornerRadius(Theme.cornerRadius)
            .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

extension View {
    func primaryButton() -> some View {
        modifier(PrimaryButtonStyle())
    }
    
    func cardStyle() -> some View {
        modifier(CardStyle())
    }
}
