//
//  Models.swift
//  MyLife - Enhanced Models
//

import Foundation
import SwiftUI

// MARK: - Beauty Models
struct Salon: Identifiable, Codable {
    let id: String
    var name: String
    var address: String
    var latitude: Double
    var longitude: Double
    var rating: Double
    var reviewCount: Int
    var imageURLs: [String]
    var services: [Service]
    var priceRange: PriceRange
    var phone: String
    var website: String?
    var openingHours: [String: String]
    var amenities: [String]
    var isWomenFriendly: Bool
    var isLGBTQFriendly: Bool
    var isHijabFriendly: Bool
    var distance: Double? // in km
}

struct Service: Identifiable, Codable {
    let id: String
    var name: String
    var price: Double
    var duration: Int
    var description: String?
}

enum PriceRange: String, Codable {
    case inexpensive = "$"
    case moderate = "$$"
    case expensive = "$$$"
}

struct Review: Identifiable, Codable {
    let id: String
    var userId: String
    var userName: String
    var userAvatar: String?
    var salonId: String
    var rating: Int
    var comment: String
    var imageURLs: [String]?
    var createdAt: Date
    var helpful: Int
    var verified: Bool
}

// MARK: - Health Models
struct PeriodLog: Identifiable, Codable {
    let id: String
    var date: Date
    var flow: FlowType?
    var symptoms: [String]
    var mood: [String]
    var notes: String
    var medications: [String]
    var temperature: Double? // body temperature
    var weight: Double? // in kg
}

enum FlowType: String, Codable, CaseIterable {
    case light = "Light"
    case medium = "Medium"
    case heavy = "Heavy"
    case spotting = "Spotting"
}

struct CycleInsight: Identifiable, Codable {
    let id: String
    var date: Date
    var type: InsightType
    var title: String
    var description: String
}

enum InsightType: String, Codable {
    case fertile = "Fertile Window"
    case ovulation = "Ovulation"
    case pms = "PMS"
    case period = "Period"
    case prediction = "Prediction"
}

// MARK: - Study Models
struct Exam: Identifiable, Codable {
    let id: String
    var name: String
    var subject: String
    var date: Date
    var weight: Double
    var studyTarget: Int
    var studyCompleted: Int
    var color: String
    var notes: String
    var reminders: [Int] // days before to remind
}

struct StudySession: Identifiable, Codable {
    let id: String
    var examId: String?
    var subject: String
    var duration: Int
    var date: Date
    var focusScore: Int?
    var notes: String?
    var topics: [String]?
}

struct StudyGoal: Identifiable, Codable {
    let id: String
    var subject: String
    var targetHours: Int
    var completedHours: Int
    var deadline: Date?
    var color: String
}

// MARK: - User Models
struct User: Identifiable, Codable {
    let id: String
    var name: String
    var email: String
    var avatarURL: String?
    var preferences: UserPreferences
}

struct UserPreferences: Codable {
    var notificationsEnabled: Bool
    var theme: AppTheme
    var cycleLength: Int
    var periodLength: Int
}

enum AppTheme: String, Codable {
    case light = "Light"
    case dark = "Dark"
    case system = "System"
}

// MARK: - Sample Data
extension Salon {
    static var sampleSalons: [Salon] {
        [
            Salon(
                id: "1",
                name: "Glow Studio",
                address: "123 Main St, San Francisco",
                latitude: 37.7749,
                longitude: -122.4194,
                rating: 4.8,
                reviewCount: 234,
                imageURLs: [],
                services: [
                    Service(id: "s1", name: "Haircut", price: 50, duration: 60, description: "Precision cut by expert stylist"),
                    Service(id: "s2", name: "Manicure", price: 35, duration: 45, description: "Luxury nail care with massage")
                ],
                priceRange: .moderate,
                phone: "415-555-0123",
                website: "www.glowstudio.com",
                openingHours: ["Mon-Fri": "9am-7pm", "Sat": "10am-6pm"],
                amenities: ["WiFi", "Coffee", "Parking"],
                isWomenFriendly: true,
                isLGBTQFriendly: true,
                isHijabFriendly: true,
                distance: 1.2
            ),
            Salon(
                id: "2",
                name: "Bliss Beauty Bar",
                address: "456 Oak Ave, San Francisco",
                latitude: 37.7833,
                longitude: -122.4167,
                rating: 4.9,
                reviewCount: 189,
                imageURLs: [],
                services: [
                    Service(id: "s3", name: "Facial", price: 85, duration: 75, description: "Rejuvenating facial treatment"),
                    Service(id: "s4", name: "Waxing", price: 45, duration: 30, description: "Gentle waxing services")
                ],
                priceRange: .expensive,
                phone: "415-555-0456",
                website: "www.blissbeauty.com",
                openingHours: ["Mon-Fri": "10am-8pm", "Sat-Sun": "9am-7pm"],
                amenities: ["WiFi", "Lounge", "Valet"],
                isWomenFriendly: true,
                isLGBTQFriendly: true,
                isHijabFriendly: true,
                distance: 2.5
            )
        ]
    }
}
