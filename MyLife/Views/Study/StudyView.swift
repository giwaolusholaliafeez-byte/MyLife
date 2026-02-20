//
//  StudyView.swift
//  MyLife - Complete Study Module
//

import SwiftUI

struct StudyView: View {
    @EnvironmentObject private var appViewModel: AppViewModel
    @State private var showingAddExam = false
    @State private var showingAddSession = false
    @State private var selectedExamId: String?
    @State private var selectedView = 0
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(.systemBackground)
                    .ignoresSafeArea()
                
                VStack {
                    // Segmented control
                    Picker("View", selection: $selectedView) {
                        Text("Dashboard").tag(0)
                        Text("Exams").tag(1)
                        Text("History").tag(2)
                    }
                    .pickerStyle(.segmented)
                    .padding()
                    
                    TabView(selection: $selectedView) {
                        StudyDashboardView(
                            showingAddExam: $showingAddExam,
                            showingAddSession: $showingAddSession,
                            selectedExamId: $selectedExamId
                        )
                        .tag(0)
                        
                        ExamsListView(
                            showingAddExam: $showingAddExam,
                            selectedExamId: $selectedExamId
                        )
                        .tag(1)
                        
                        StudyHistoryView()
                            .tag(2)
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                }
            }
            .navigationTitle("Study Hub")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Study Hub")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.pink)
                }
            }
            .sheet(isPresented: $showingAddExam) {
                AddExamView()
            }
            .sheet(isPresented: $showingAddSession) {
                AddSessionView(selectedExamId: $selectedExamId)
            }
        }
    }
}

struct StudyDashboardView: View {
    @EnvironmentObject private var appViewModel: AppViewModel
    @Binding var showingAddExam: Bool
    @Binding var showingAddSession: Bool
    @Binding var selectedExamId: String?
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Today's focus card
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text("Today's Focus")
                                .font(.headline)
                            Text("\(appViewModel.todayStudySessions.count) sessions completed")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        Spacer()
                        
                        Button {
                            showingAddSession = true
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                                .foregroundColor(.pink)
                        }
                    }
                    
                    // Progress bar
                    let progress = min(Double(appViewModel.todayStudySessions.count) / 5.0, 1.0)
                    ProgressView(value: progress)
                        .tint(.pink)
                    
                    HStack {
                        Text("\(appViewModel.totalStudyHoursThisWeek) hours this week")
                            .font(.caption)
                            .foregroundColor(.pink)
                        Spacer()
                        Text("Goal: 20 hrs/week")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(12)
                .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
                
                // Upcoming exams
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Upcoming Exams")
                            .font(.headline)
                        Spacer()
                        Button {
                            showingAddExam = true
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                                .foregroundColor(.pink)
                        }
                    }
                    
                    if appViewModel.upcomingExams.isEmpty {
                        VStack {
                            Image(systemName: "calendar.badge.plus")
                                .font(.largeTitle)
                                .foregroundColor(.gray)
                                .padding()
                            Text("No upcoming exams")
                                .font(.body)
                                .foregroundColor(.gray)
                            Button("Add Your First Exam") {
                                showingAddExam = true
                            }
                            .font(.caption)
                            .foregroundColor(.pink)
                            .padding(.top, 4)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                    } else {
                        ForEach(appViewModel.upcomingExams.prefix(3)) { exam in
                            ExamRow(exam: exam)
                                .onTapGesture {
                                    selectedExamId = exam.id
                                }
                        }
                        
                        if appViewModel.upcomingExams.count > 3 {
                            NavigationLink(destination: ExamsListView(
                                showingAddExam: $showingAddExam,
                                selectedExamId: $selectedExamId
                            )) {
                                Text("View All \(appViewModel.upcomingExams.count) Exams")
                                    .font(.caption)
                                    .foregroundColor(.pink)
                            }
                        }
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(12)
                .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
                
                // Recent study sessions
                VStack(alignment: .leading, spacing: 12) {
                    Text("Recent Sessions")
                        .font(.headline)
                    
                    if appViewModel.studySessions.isEmpty {
                        HStack {
                            Image(systemName: "timer")
                                .foregroundColor(.gray)
                            Text("No study sessions yet")
                                .font(.body)
                                .foregroundColor(.gray)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                    } else {
                        ForEach(appViewModel.studySessions.prefix(3)) { session in
                            SessionRow(session: session)
                        }
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(12)
                .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
                
                // Study tips
                VStack(alignment: .leading, spacing: 12) {
                    Text("Study Tips")
                        .font(.headline)
                    
                    TipRow(icon: "timer", text: "Use Pomodoro technique (25 min focus)")
                    TipRow(icon: "brain.head.profile", text: "Take breaks every hour")
                    TipRow(icon: "chart.line.uptrend.xyaxis", text: "Track your progress daily")
                    TipRow(icon: "moon.stars.fill", text: "Get 7-8 hours of sleep before exams")
                    TipRow(icon: "applelogo", text: "Stay hydrated and eat well")
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(12)
                .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
            }
            .padding()
        }
    }
}

struct ExamsListView: View {
    @EnvironmentObject private var appViewModel: AppViewModel
    @Binding var showingAddExam: Bool
    @Binding var selectedExamId: String?
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                HStack {
                    Text("All Exams")
                        .font(.headline)
                    Spacer()
                    Button {
                        showingAddExam = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(.pink)
                    }
                }
                .padding(.horizontal)
                
                if appViewModel.exams.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "calendar.badge.plus")
                            .font(.system(size: 50))
                            .foregroundColor(.gray)
                        Text("No exams added yet")
                            .font(.headline)
                            .foregroundColor(.gray)
                        Text("Add your first exam to start tracking")
                            .font(.caption)
                            .foregroundColor(.gray)
                        Button("Add Exam") {
                            showingAddExam = true
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.pink)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                } else {
                    ForEach(appViewModel.exams) { exam in
                        ExamRow(exam: exam)
                            .onTapGesture {
                                selectedExamId = exam.id
                            }
                    }
                }
            }
            .padding()
        }
    }
}

struct StudyHistoryView: View {
    @EnvironmentObject private var appViewModel: AppViewModel
    
    // Group sessions by date
    var groupedSessions: [Date: [StudySession]] {
        Dictionary(grouping: appViewModel.studySessions) { session in
            Calendar.current.startOfDay(for: session.date)
        }
    }
    
    var sortedDates: [Date] {
        groupedSessions.keys.sorted().reversed()
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Stats summary
                HStack {
                    let stats = appViewModel.getStudyStats()
                    StatCard(
                        title: "Total Hours",
                        value: "\(stats.total)",
                        icon: "clock.fill",
                        color: .pink
                    )
                    
                    StatCard(
                        title: "Avg Focus",
                        value: String(format: "%.1f", stats.averageFocus),
                        icon: "brain.head.profile",
                        color: .purple
                    )
                    
                    StatCard(
                        title: "Sessions",
                        value: "\(stats.sessions)",
                        icon: "number.circle.fill",
                        color: .orange
                    )
                }
                .padding(.horizontal)
                
                // Session history by date
                if appViewModel.studySessions.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "clock.arrow.circlepath")
                            .font(.system(size: 50))
                            .foregroundColor(.gray)
                        Text("No study history yet")
                            .font(.headline)
                            .foregroundColor(.gray)
                        Text("Start a study session to see your progress")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                } else {
                    ForEach(sortedDates, id: \.self) { date in
                        if let sessions = groupedSessions[date] {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(date, style: .date)
                                    .font(.headline)
                                    .foregroundColor(.pink)
                                
                                ForEach(sessions) { session in
                                    SessionHistoryRow(session: session)
                                }
                            }
                            .padding()
                            .background(Color(.systemBackground))
                            .cornerRadius(12)
                            .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .padding(.vertical)
        }
    }
}

struct SessionHistoryRow: View {
    let session: StudySession
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(session.subject)
                    .font(.headline)
                Text(session.date, style: .time)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Text("\(session.duration) min")
                .font(.headline)
                .foregroundColor(.pink)
            
            if let focus = session.focusScore {
                Text("\(focus)/10")
                    .font(.caption)
                    .padding(4)
                    .background(Color.pink.opacity(0.1))
                    .cornerRadius(4)
            }
        }
        .padding(.vertical, 4)
    }
}

struct ExamRow: View {
    let exam: Exam
    
    var daysUntil: Int {
        Calendar.current.dateComponents([.day], from: Date(), to: exam.date).day ?? 0
    }
    
    var progress: Double {
        guard exam.studyTarget > 0 else { return 0 }
        return Double(exam.studyCompleted) / Double(exam.studyTarget)
    }
    
    var statusColor: Color {
        if daysUntil < 0 {
            return .gray
        } else if daysUntil < 3 {
            return .red
        } else if daysUntil < 7 {
            return .orange
        } else {
            return .green
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading) {
                    Text(exam.name)
                        .font(.headline)
                    Text(exam.subject)
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                if daysUntil >= 0 {
                    Text("\(daysUntil) days")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(statusColor.opacity(0.2))
                        .foregroundColor(statusColor)
                        .cornerRadius(4)
                } else {
                    Text("Past due")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.gray.opacity(0.2))
                        .foregroundColor(.gray)
                        .cornerRadius(4)
                }
            }
            
            ProgressView(value: max(progress, 0), total: 1.0)
                .tint(Color(hex: exam.color))
            
            HStack {
                Text("\(exam.studyCompleted)/\(exam.studyTarget) hrs")
                    .font(.caption)
                Spacer()
                Text("\(Int(exam.weight * 100))% of grade")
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

struct SessionRow: View {
    let session: StudySession
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(session.subject)
                    .font(.headline)
                Text(session.date, style: .time)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Text("\(session.duration) min")
                .font(.headline)
                .foregroundColor(.pink)
            
            if let focus = session.focusScore {
                Text("\(focus)/10")
                    .font(.caption)
                    .padding(4)
                    .background(Color.pink.opacity(0.1))
                    .cornerRadius(4)
            }
        }
        .padding()
        .background(Color.pink.opacity(0.05))
        .cornerRadius(8)
    }
}

struct TipRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.pink)
                .frame(width: 30)
            Text(text)
                .font(.caption)
                .foregroundColor(.primary)
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

struct AddExamView: View {
    @EnvironmentObject private var appViewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var subject = ""
    @State private var date = Date().addingTimeInterval(7*24*60*60)
    @State private var weight = 0.5
    @State private var studyTarget = 20
    @State private var color = "#8B5A7E"
    @State private var notes = ""
    @State private var reminders: [Int] = [7, 3, 1]
    
    let colors = ["#8B5A7E", "#9B8B9F", "#C97C5D", "#7B9E7B", "#E6B89C", "#C97C7C"]
    
    var body: some View {
        NavigationView {
            Form {
                Section("Exam Details") {
                    TextField("Exam Name", text: $name)
                    TextField("Subject", text: $subject)
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                }
                
                Section("Grading") {
                    HStack {
                        Text("Weight: \(Int(weight * 100))%")
                        Slider(value: $weight, in: 0...1, step: 0.05)
                    }
                }
                
                Section("Study Goal") {
                    Stepper("Target: \(studyTarget) hours", value: $studyTarget, in: 1...100)
                }
                
                Section("Reminders") {
                    ForEach([7, 3, 1], id: \.self) { day in
                        HStack {
                            Text("\(day) days before")
                            Spacer()
                            if reminders.contains(day) {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.pink)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if reminders.contains(day) {
                                reminders.removeAll { $0 == day }
                            } else {
                                reminders.append(day)
                            }
                        }
                    }
                }
                
                Section("Color") {
                    HStack {
                        ForEach(colors, id: \.self) { hex in
                            Circle()
                                .fill(Color(hex: hex))
                                .frame(width: 30, height: 30)
                                .overlay(
                                    Circle()
                                        .stroke(color == hex ? Color.pink : Color.clear, lineWidth: 2)
                                )
                                .onTapGesture {
                                    color = hex
                                }
                        }
                    }
                }
                
                Section("Notes") {
                    TextEditor(text: $notes)
                        .frame(height: 100)
                }
            }
            .navigationTitle("Add Exam")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let exam = Exam(
                            id: UUID().uuidString,
                            name: name,
                            subject: subject,
                            date: date,
                            weight: weight,
                            studyTarget: studyTarget,
                            studyCompleted: 0,
                            color: color,
                            notes: notes,
                            reminders: reminders
                        )
                        appViewModel.addExam(exam)
                        dismiss()
                    }
                    .disabled(name.isEmpty || subject.isEmpty)
                }
            }
        }
    }
}

struct AddSessionView: View {
    @Binding var selectedExamId: String?
    @EnvironmentObject private var appViewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var subject = ""
    @State private var duration = 25
    @State private var focusScore = 5
    @State private var notes = ""
    @State private var selectedTopics: Set<String> = []
    
    let commonTopics = ["Chapter 1", "Chapter 2", "Review", "Practice Problems", "Flashcards", "Past Papers"]
    
    var body: some View {
        NavigationView {
            Form {
                Section("Session Details") {
                    Picker("Subject", selection: $subject) {
                        Text("Select subject").tag("")
                        ForEach(Array(Set(appViewModel.exams.map { $0.subject })), id: \.self) { subject in
                            Text(subject).tag(subject)
                        }
                    }
                    
                    Stepper("Duration: \(duration) minutes", value: $duration, in: 5...120, step: 5)
                    
                    Picker("Focus Score", selection: $focusScore) {
                        ForEach(1...10, id: \.self) { score in
                            Text("\(score)").tag(score)
                        }
                    }
                }
                
                Section("Topics Covered") {
                    ForEach(commonTopics, id: \.self) { topic in
                        HStack {
                            Text(topic)
                            Spacer()
                            if selectedTopics.contains(topic) {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.pink)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if selectedTopics.contains(topic) {
                                selectedTopics.remove(topic)
                            } else {
                                selectedTopics.insert(topic)
                            }
                        }
                    }
                }
                
                Section("Notes") {
                    TextEditor(text: $notes)
                        .frame(height: 100)
                }
            }
            .navigationTitle("Study Session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let session = StudySession(
                            id: UUID().uuidString,
                            examId: selectedExamId,
                            subject: subject.isEmpty ? "General" : subject,
                            duration: duration,
                            date: Date(),
                            focusScore: focusScore,
                            notes: notes.isEmpty ? nil : notes,
                            topics: Array(selectedTopics)
                        )
                        appViewModel.addStudySession(session)
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    StudyView()
        .environmentObject(AppViewModel())
}
