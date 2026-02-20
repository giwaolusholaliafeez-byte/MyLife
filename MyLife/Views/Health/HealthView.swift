//
//  HealthView.swift
//  MyLife - Complete Health Module
//

import SwiftUI

struct HealthView: View {
    @EnvironmentObject private var appViewModel: AppViewModel
    @State private var selectedDate = Date()
    @State private var showingAddLog = false
    @State private var selectedView = 0
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(.systemBackground)
                    .ignoresSafeArea()
                
                VStack {
                    // Segmented control
                    Picker("View", selection: $selectedView) {
                        Text("Calendar").tag(0)
                        Text("Insights").tag(1)
                        Text("History").tag(2)
                    }
                    .pickerStyle(.segmented)
                    .padding()
                    
                    TabView(selection: $selectedView) {
                        CalendarView(selectedDate: $selectedDate, showingAddLog: $showingAddLog)
                            .tag(0)
                        
                        HealthInsightsView()
                            .tag(1)
                        
                        HealthHistoryView()
                            .tag(2)
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                }
            }
            .navigationTitle("Cycle Care")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Cycle Care")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.pink)
                }
            }
            .sheet(isPresented: $showingAddLog) {
                AddPeriodLogView(selectedDate: selectedDate)
            }
        }
    }
}

struct CalendarView: View {
    @Binding var selectedDate: Date
    @Binding var showingAddLog: Bool
    @EnvironmentObject private var appViewModel: AppViewModel
    
    private let calendar = Calendar.current
    private let days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
    @State private var currentMonth = Date()
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Month selector
                HStack {
                    Button {
                        currentMonth = calendar.date(byAdding: .month, value: -1, to: currentMonth) ?? currentMonth
                    } label: {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.pink)
                    }
                    
                    Spacer()
                    
                    Text(currentMonth, format: .dateTime.month().year())
                        .font(.headline)
                    
                    Spacer()
                    
                    Button {
                        currentMonth = calendar.date(byAdding: .month, value: 1, to: currentMonth) ?? currentMonth
                    } label: {
                        Image(systemName: "chevron.right")
                            .foregroundColor(.pink)
                    }
                }
                .padding(.horizontal)
                
                // Day headers
                HStack {
                    ForEach(days, id: \.self) { day in
                        Text(day)
                            .font(.caption)
                            .frame(maxWidth: .infinity)
                            .foregroundColor(.gray)
                    }
                }
                
                // Calendar grid
                let daysInMonth = calendar.range(of: .day, in: .month, for: currentMonth)?.count ?? 30
                let firstDayOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: currentMonth))!
                let firstWeekday = calendar.component(.weekday, from: firstDayOfMonth) - 1
                
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                    ForEach(0..<firstWeekday, id: \.self) { _ in
                        Text("")
                            .frame(height: 40)
                    }
                    
                    ForEach(1...daysInMonth, id: \.self) { day in
                        let date = calendar.date(byAdding: .day, value: day - 1, to: firstDayOfMonth)!
                        let log = appViewModel.periodLogs.first { calendar.isDate($0.date, inSameDayAs: date) }
                        
                        DayCell(day: day, date: date, log: log, isSelected: calendar.isDate(date, inSameDayAs: selectedDate))
                            .onTapGesture {
                                selectedDate = date
                            }
                    }
                }
                
                // Selected day details
                if let log = appViewModel.periodLogs.first(where: {
                    calendar.isDate($0.date, inSameDayAs: selectedDate)
                }) {
                    PeriodLogDetailView(log: log)
                        .padding(.top)
                } else {
                    VStack(spacing: 12) {
                        Text("No log for this day")
                            .foregroundColor(.gray)
                        
                        Button("Log Period") {
                            showingAddLog = true
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.pink)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(12)
                    .padding(.top)
                }
                
                // Cycle prediction
                if let nextDate = calculateNextPeriod() {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Next Period")
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        HStack {
                            Text(nextDate, style: .date)
                                .font(.body)
                            Spacer()
                            let days = Calendar.current.dateComponents([.day], from: Date(), to: nextDate).day ?? 0
                            Text("in \(days) days")
                                .font(.caption)
                                .foregroundColor(.pink)
                        }
                        .padding()
                        .background(Color.pink.opacity(0.1))
                        .cornerRadius(12)
                    }
                    .padding(.top)
                }
            }
            .padding()
        }
    }
    
    func calculateNextPeriod() -> Date? {
        let periodStarts = appViewModel.periodLogs
            .filter { $0.flow != nil }
            .map { $0.date }
            .sorted()
        
        guard let lastStart = periodStarts.last,
              periodStarts.count >= 2 else { return nil }
        
        var lengths: [Int] = []
        for i in 1..<periodStarts.count {
            let days = Calendar.current.dateComponents([.day], from: periodStarts[i-1], to: periodStarts[i]).day ?? 0
            if days > 0 && days < 40 {
                lengths.append(days)
            }
        }
        
        guard !lengths.isEmpty else { return nil }
        let avg = lengths.reduce(0, +) / lengths.count
        return Calendar.current.date(byAdding: .day, value: avg, to: lastStart)
    }
}

struct DayCell: View {
    let day: Int
    let date: Date
    let log: PeriodLog?
    let isSelected: Bool
    
    var body: some View {
        Text("\(day)")
            .font(.body)
            .frame(height: 40)
            .frame(maxWidth: .infinity)
            .background(backgroundColor)
            .foregroundColor(isSelected ? .white : .primary)
            .clipShape(Circle())
            .overlay(
                Circle()
                    .stroke(isSelected ? Color.pink : Color.clear, lineWidth: 2)
            )
    }
    
    var backgroundColor: Color {
        if isSelected {
            return .pink
        }
        if let log = log {
            switch log.flow {
            case .heavy:
                return Color.red.opacity(0.3)
            case .medium:
                return Color.pink.opacity(0.3)
            case .light:
                return Color.purple.opacity(0.3)
            case .spotting:
                return Color.orange.opacity(0.3)
            case .none:
                return .clear
            }
        }
        return .clear
    }
}

struct PeriodLogDetailView: View {
    let log: PeriodLog
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "heart.fill")
                    .foregroundColor(.pink)
                Text("Period Details")
                    .font(.headline)
            }
            
            if let flow = log.flow {
                HStack {
                    Text("Flow:")
                        .font(.body)
                        .bold()
                    Text(flow.rawValue)
                        .font(.body)
                        .foregroundColor(flowColor(flow))
                }
            }
            
            if !log.symptoms.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Symptoms:")
                        .font(.body)
                        .bold()
                    
                    FlowLayout(spacing: 8) {
                        ForEach(log.symptoms, id: \.self) { symptom in
                            Text(symptom)
                                .font(.caption)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.pink.opacity(0.1))
                                .cornerRadius(8)
                        }
                    }
                }
            }
            
            if !log.mood.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Mood:")
                        .font(.body)
                        .bold()
                    
                    FlowLayout(spacing: 8) {
                        ForEach(log.mood, id: \.self) { mood in
                            Text(mood)
                                .font(.caption)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.purple.opacity(0.1))
                                .cornerRadius(8)
                        }
                    }
                }
            }
            
            if !log.notes.isEmpty {
                VStack(alignment: .leading) {
                    Text("Notes:")
                        .font(.body)
                        .bold()
                    Text(log.notes)
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.pink.opacity(0.1))
        .cornerRadius(12)
    }
    
    func flowColor(_ flow: FlowType) -> Color {
        switch flow {
        case .heavy: return .red
        case .medium: return .pink
        case .light: return .purple
        case .spotting: return .orange
        }
    }
}

struct HealthInsightsView: View {
    @EnvironmentObject private var appViewModel: AppViewModel
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Cycle statistics
                VStack(alignment: .leading, spacing: 12) {
                    Text("Cycle Statistics")
                        .font(.headline)
                    
                    let avgCycle = calculateAverageCycleLength()
                    let nextDate = calculateNextPeriodDate()
                    
                    HStack {
                        StatCard(
                            title: "Average Cycle",
                            value: "\(avgCycle) days",
                            icon: "calendar"
                        )
                        
                        StatCard(
                            title: "Periods Logged",
                            value: "\(appViewModel.periodLogs.count)",
                            icon: "heart.fill"
                        )
                    }
                    
                    if let nextDate = nextDate {
                        let daysUntil = Calendar.current.dateComponents([.day], from: Date(), to: nextDate).day ?? 0
                        StatCard(
                            title: "Next Period",
                            value: "in \(daysUntil) days",
                            icon: "clock.fill"
                        )
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(12)
                .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
                
                // Symptoms analysis
                VStack(alignment: .leading, spacing: 12) {
                    Text("Common Symptoms")
                        .font(.headline)
                    
                    let symptoms = appViewModel.periodLogs.flatMap { $0.symptoms }
                    let symptomCounts = Dictionary(grouping: symptoms, by: { $0 })
                        .mapValues { $0.count }
                        .sorted { $0.value > $1.value }
                    
                    if symptomCounts.isEmpty {
                        Text("No symptoms logged yet")
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding()
                    } else {
                        ForEach(symptomCounts.prefix(5), id: \.key) { symptom, count in
                            HStack {
                                Text(symptom)
                                    .font(.body)
                                Spacer()
                                Text("\(count) times")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(12)
                .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
                
                // Mood patterns
                VStack(alignment: .leading, spacing: 12) {
                    Text("Mood Patterns")
                        .font(.headline)
                    
                    let moods = appViewModel.periodLogs.flatMap { $0.mood }
                    let moodCounts = Dictionary(grouping: moods, by: { $0 })
                        .mapValues { $0.count }
                        .sorted { $0.value > $1.value }
                    
                    if moodCounts.isEmpty {
                        Text("No moods logged yet")
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding()
                    } else {
                        ForEach(moodCounts.prefix(5), id: \.key) { mood, count in
                            HStack {
                                Text(mood)
                                    .font(.body)
                                Spacer()
                                Text("\(count) times")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(12)
                .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
            }
            .padding()
        }
    }
    
    func calculateAverageCycleLength() -> Int {
        let periodStarts = appViewModel.periodLogs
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
    
    func calculateNextPeriodDate() -> Date? {
        let periodStarts = appViewModel.periodLogs
            .filter { $0.flow != nil }
            .map { $0.date }
            .sorted()
        
        guard let lastStart = periodStarts.last,
              periodStarts.count >= 2 else { return nil }
        
        var lengths: [Int] = []
        for i in 1..<periodStarts.count {
            let days = Calendar.current.dateComponents([.day], from: periodStarts[i-1], to: periodStarts[i]).day ?? 0
            if days > 0 && days < 40 {
                lengths.append(days)
            }
        }
        
        guard !lengths.isEmpty else { return nil }
        let avg = lengths.reduce(0, +) / lengths.count
        return Calendar.current.date(byAdding: .day, value: avg, to: lastStart)
    }
}

struct HealthHistoryView: View {
    @EnvironmentObject private var appViewModel: AppViewModel
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(appViewModel.periodLogs) { log in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(log.date, style: .date)
                                .font(.headline)
                            Spacer()
                            if let flow = log.flow {
                                Text(flow.rawValue)
                                    .font(.caption)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(flowColor(flow).opacity(0.2))
                                    .foregroundColor(flowColor(flow))
                                    .cornerRadius(4)
                            }
                        }
                        
                        if !log.symptoms.isEmpty {
                            Text("Symptoms: \(log.symptoms.joined(separator: ", "))")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        
                        if !log.mood.isEmpty {
                            Text("Mood: \(log.mood.joined(separator: ", "))")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        
                        if !log.notes.isEmpty {
                            Text("Notes: \(log.notes)")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(10)
                    .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
                }
            }
            .padding()
        }
    }
    
    func flowColor(_ flow: FlowType) -> Color {
        switch flow {
        case .heavy: return .red
        case .medium: return .pink
        case .light: return .purple
        case .spotting: return .orange
        }
    }
}

struct AddPeriodLogView: View {
    let selectedDate: Date
    @EnvironmentObject private var appViewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var flow: FlowType?
    @State private var selectedSymptoms: Set<String> = []
    @State private var selectedMoods: Set<String> = []
    @State private var notes = ""
    
    let symptoms = ["Cramps", "Headache", "Fatigue", "Bloating", "Nausea", "Backache", "Breast Tenderness", "Acne"]
    let moods = ["Happy", "Sad", "Irritable", "Anxious", "Calm", "Energetic", "Tired", "Emotional"]
    
    var body: some View {
        NavigationView {
            Form {
                Section("Date") {
                    Text(selectedDate, style: .date)
                }
                
                Section("Flow") {
                    Picker("Flow", selection: $flow) {
                        Text("None").tag(FlowType?.none)
                        ForEach(FlowType.allCases, id: \.self) { flowType in
                            Text(flowType.rawValue).tag(Optional(flowType))
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                Section("Symptoms") {
                    ForEach(symptoms, id: \.self) { symptom in
                        HStack {
                            Text(symptom)
                                .font(.body)
                            Spacer()
                            if selectedSymptoms.contains(symptom) {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.pink)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if selectedSymptoms.contains(symptom) {
                                selectedSymptoms.remove(symptom)
                            } else {
                                selectedSymptoms.insert(symptom)
                            }
                        }
                    }
                }
                
                Section("Mood") {
                    ForEach(moods, id: \.self) { mood in
                        HStack {
                            Text(mood)
                                .font(.body)
                            Spacer()
                            if selectedMoods.contains(mood) {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.pink)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if selectedMoods.contains(mood) {
                                selectedMoods.remove(mood)
                            } else {
                                selectedMoods.insert(mood)
                            }
                        }
                    }
                }
                
                Section("Notes") {
                    TextEditor(text: $notes)
                        .frame(height: 100)
                }
            }
            .navigationTitle("Log Period")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let log = PeriodLog(
                            id: UUID().uuidString,
                            date: selectedDate,
                            flow: flow,
                            symptoms: Array(selectedSymptoms),
                            mood: Array(selectedMoods),
                            notes: notes,
                            medications: []
                        )
                        appViewModel.addPeriodLog(log)
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    HealthView()
        .environmentObject(AppViewModel())
}
