//
//  AppViewModel.swift
//  MyLife - Complete Functionality
//

import Foundation
import SwiftUI
import Combine

class AppViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var periodLogs: [PeriodLog] = []
    @Published var exams: [Exam] = []
    @Published var studySessions: [StudySession] = []
    @Published var favoriteSalons: Set<String> = []
    @Published var recentSearches: [String] = []
    @Published var isLoading = false
    @Published var message: String = "Welcome to MyLife!"
    @Published var notificationsEnabled = true
    
    // MARK: - Computed Properties
    var upcomingExams: [Exam] {
        exams.filter { $0.date > Date() }
            .sorted { $0.date < $1.date }
    }
    
    var todayStudySessions: [StudySession] {
        studySessions.filter {
            Calendar.current.isDateInToday($0.date)
        }
    }
    
    var totalStudyHoursThisWeek: Int {
        let thisWeek = studySessions.filter {
            Calendar.current.isDate($0.date, equalTo: Date(), toGranularity: .weekOfYear)
        }
        return thisWeek.reduce(0) { $0 + $1.duration } / 60
    }
    
    var averageCycleLength: Int {
        calculateAverageCycleLength()
    }
    
    var nextPeriodDate: Date? {
        calculateNextPeriodDate()
    }
    
    // MARK: - Initialization
    init() {
        loadData()
    }
    
    // MARK: - Data Persistence
    func loadData() {
        isLoading = true
        
        if let data = UserDefaults.standard.data(forKey: "periodLogs"),
           let logs = try? JSONDecoder().decode([PeriodLog].self, from: data) {
            periodLogs = logs
        }
        
        if let data = UserDefaults.standard.data(forKey: "exams"),
           let loadedExams = try? JSONDecoder().decode([Exam].self, from: data) {
            exams = loadedExams
        }
        
        if let data = UserDefaults.standard.data(forKey: "studySessions"),
           let sessions = try? JSONDecoder().decode([StudySession].self, from: data) {
            studySessions = sessions
        }
        
        if let data = UserDefaults.standard.array(forKey: "favoriteSalons") as? [String] {
            favoriteSalons = Set(data)
        }
        
        isLoading = false
    }
    
    private func saveData() {
        if let encoded = try? JSONEncoder().encode(periodLogs) {
            UserDefaults.standard.set(encoded, forKey: "periodLogs")
        }
        if let encoded = try? JSONEncoder().encode(exams) {
            UserDefaults.standard.set(encoded, forKey: "exams")
        }
        if let encoded = try? JSONEncoder().encode(studySessions) {
            UserDefaults.standard.set(encoded, forKey: "studySessions")
        }
        UserDefaults.standard.set(Array(favoriteSalons), forKey: "favoriteSalons")
    }
    
    // MARK: - Period Tracking
    func addPeriodLog(_ log: PeriodLog) {
        periodLogs.append(log)
        periodLogs.sort { $0.date > $1.date }
        saveData()
        
        // Schedule notification if enabled
        if notificationsEnabled, let nextDate = nextPeriodDate {
            scheduleNotification(for: nextDate, title: "Period Coming Soon", body: "Your next period is predicted to start soon.")
        }
    }
    
    func updatePeriodLog(_ log: PeriodLog) {
        if let index = periodLogs.firstIndex(where: { $0.id == log.id }) {
            periodLogs[index] = log
            saveData()
        }
    }
    
    func deletePeriodLog(_ id: String) {
        periodLogs.removeAll { $0.id == id }
        saveData()
    }
    
    private func calculateAverageCycleLength() -> Int {
        let periodStarts = periodLogs
            .filter { $0.flow != nil }
            .map { $0.date }
            .sorted()
        
        guard periodStarts.count >= 2 else { return 28 }
        
        var lengths: [Int] = []
        for i in 1..<periodStarts.count {
            let days = Calendar.current.dateComponents([.day], from: periodStarts[i-1], to: periodStarts[i]).day ?? 0
            if days > 0 && days < 40 {
                lengths.append(days)
            }
        }
        
        guard !lengths.isEmpty else { return 28 }
        return lengths.reduce(0, +) / lengths.count
    }
    
    private func calculateNextPeriodDate() -> Date? {
        let periodStarts = periodLogs
            .filter { $0.flow != nil }
            .map { $0.date }
            .sorted()
        
        guard let lastStart = periodStarts.last else { return nil }
        return Calendar.current.date(byAdding: .day, value: averageCycleLength, to: lastStart)
    }
    
    // MARK: - Exam Tracking
    func addExam(_ exam: Exam) {
        exams.append(exam)
        exams.sort { $0.date < $1.date }
        saveData()
        
        if notificationsEnabled {
            let daysBefore = [7, 3, 1]
            for day in daysBefore {
                if let reminderDate = Calendar.current.date(byAdding: .day, value: -day, to: exam.date) {
                    scheduleNotification(for: reminderDate, title: "Exam Reminder", body: "\(exam.name) is in \(day) days!")
                }
            }
        }
    }
    
    func updateExam(_ exam: Exam) {
        if let index = exams.firstIndex(where: { $0.id == exam.id }) {
            exams[index] = exam
            saveData()
        }
    }
    
    func deleteExam(_ id: String) {
        exams.removeAll { $0.id == id }
        saveData()
    }
    
    // MARK: - Study Sessions
    func addStudySession(_ session: StudySession) {
        studySessions.append(session)
        saveData()
    }
    
    func getStudyStats(for examId: String? = nil) -> (total: Int, averageFocus: Double, sessions: Int) {
        let sessions = examId == nil ? studySessions : studySessions.filter { $0.examId == examId }
        let total = sessions.reduce(0) { $0 + $1.duration } / 60
        let focusScores = sessions.compactMap { $0.focusScore }
        let averageFocus = focusScores.isEmpty ? 0 : Double(focusScores.reduce(0, +)) / Double(focusScores.count)
        return (total, averageFocus, sessions.count)
    }
    
    // MARK: - Beauty Features
    func toggleFavorite(_ salonId: String) {
        if favoriteSalons.contains(salonId) {
            favoriteSalons.remove(salonId)
        } else {
            favoriteSalons.insert(salonId)
        }
        saveData()
    }
    
    func isFavorite(_ salonId: String) -> Bool {
        favoriteSalons.contains(salonId)
    }
    
    func addRecentSearch(_ query: String) {
        recentSearches.removeAll { $0 == query }
        recentSearches.insert(query, at: 0)
        if recentSearches.count > 10 {
            recentSearches.removeLast()
        }
        UserDefaults.standard.set(recentSearches, forKey: "recentSearches")
    }
    
    // MARK: - Notifications
    private func scheduleNotification(for date: Date, title: String, body: String) {
        // In a real app, you'd use UNUserNotificationCenter here
        print("Notification scheduled: \(title) - \(body)")
    }
}
