//
//  HomeView.swift
//  SmartPlanner
//
//  Created by 濵川桜子 on 2025/12/10.
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(GoogleAuthManager.self) private var authManager
    @Query(sort: \Schedule.startDate) private var allSchedules: [Schedule]
    @Query(sort: \Task.dueDate) private var allTasks: [Task]
    @Query(sort: \Alarm.time) private var allAlarms: [Alarm]

    private var upcomingSchedules: [Schedule] {
        let calendar = Calendar.current
        let startOfToday = calendar.startOfDay(for: Date())
        // 今日以降の予定を表示（時刻に関係なく）
        return allSchedules.filter { $0.startDate >= startOfToday }
    }

    private var pendingTasks: [Task] {
        allTasks.filter { !$0.isCompleted }
    }

    private var activeAlarms: [Alarm] {
        allAlarms.filter { $0.isEnabled }
    }

    // 今日締切の全課題（SwiftData + DemoAssignment）
    private var todayDueTasks: [TodayTaskItem] {
        var items: [TodayTaskItem] = []
        let calendar = Calendar.current

        // SwiftDataの課題
        for task in pendingTasks where calendar.isDateInToday(task.dueDate) {
            items.append(.swiftData(task))
        }

        // DemoAssignment
        for assignment in authManager.assignments where calendar.isDateInToday(assignment.dueDate) {
            items.append(.demo(assignment))
        }

        return items.sorted { $0.dueDate < $1.dueDate }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // 今日の日付
                    dateHeaderSection

                    // 次の予定
                    nextScheduleSection

                    // 今日締切の課題
                    todayTasksSection

                    // 次のアラーム
                    nextAlarmSection
                }
                .padding()
            }
            .navigationTitle("ホーム")
            .background(Color(.systemGroupedBackground))
        }
    }

    // MARK: - 日付ヘッダー
    private var dateHeaderSection: some View {
        VStack(spacing: 4) {
            Text(Date(), format: .dateTime.year().month().day().weekday())
                .font(.title2)
                .fontWeight(.semibold)

            Text(greetingMessage)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }

    private var greetingMessage: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12:
            return "おはようございます"
        case 12..<17:
            return "こんにちは"
        default:
            return "こんばんは"
        }
    }

    // MARK: - 次の予定
    private var nextScheduleSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "calendar")
                    .foregroundStyle(.blue)
                Text("次の予定")
                    .font(.headline)
                Spacer()
            }

            if let nextSchedule = upcomingSchedules.first {
                VStack(alignment: .leading, spacing: 8) {
                    Text(nextSchedule.title)
                        .font(.title3)
                        .fontWeight(.medium)

                    HStack {
                        Image(systemName: "clock")
                            .font(.caption)
                        Text(nextSchedule.startDate, format: .dateTime.month().day().hour().minute())
                            .font(.subheadline)
                    }
                    .foregroundStyle(.secondary)

                    if !nextSchedule.location.isEmpty {
                        HStack {
                            Image(systemName: "location")
                                .font(.caption)
                            Text(nextSchedule.location)
                                .font(.subheadline)
                        }
                        .foregroundStyle(.secondary)
                    }

                    // カウントダウン
                    Text(timeUntil(nextSchedule.startDate))
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.blue.opacity(0.1))
                        .foregroundStyle(.blue)
                        .cornerRadius(8)
                }
            } else {
                Text("予定はありません")
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }

    // MARK: - 今日締切の課題
    private var todayTasksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "checkmark.circle")
                    .foregroundStyle(.orange)
                Text("今日締切の課題")
                    .font(.headline)
                Spacer()
            }

            if todayDueTasks.isEmpty {
                Text("今日締切の課題はありません")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(todayDueTasks.prefix(3)) { item in
                    HStack {
                        Circle()
                            .fill(item.priorityColor)
                            .frame(width: 8, height: 8)

                        VStack(alignment: .leading) {
                            Text(item.title)
                                .font(.subheadline)
                            if !item.courseName.isEmpty {
                                Text(item.courseName)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }

                        Spacer()

                        Text(item.dueDate, format: .dateTime.hour().minute())
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                if todayDueTasks.count > 3 {
                    Text("他 \(todayDueTasks.count - 3) 件")
                        .font(.caption)
                        .foregroundStyle(.blue)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }

    // MARK: - 次のアラーム
    private var nextAlarmSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "alarm")
                    .foregroundStyle(.purple)
                Text("次のアラーム")
                    .font(.headline)
                Spacer()
            }

            if let nextAlarm = activeAlarms.first {
                HStack {
                    Text(nextAlarm.time, format: .dateTime.hour().minute())
                        .font(.title)
                        .fontWeight(.medium)

                    Spacer()

                    VStack(alignment: .trailing) {
                        Text(nextAlarm.title)
                            .font(.subheadline)
                        Text(nextAlarm.repeatDaysText)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            } else {
                Text("設定されたアラームはありません")
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }

    // MARK: - ヘルパー関数
    private func timeUntil(_ date: Date) -> String {
        let interval = date.timeIntervalSince(Date())
        if interval < 0 {
            return "開始済み"
        }

        let hours = Int(interval) / 3600
        let minutes = (Int(interval) % 3600) / 60

        if hours > 24 {
            let days = hours / 24
            return "\(days)日後"
        } else if hours > 0 {
            return "\(hours)時間\(minutes)分後"
        } else {
            return "\(minutes)分後"
        }
    }

    private func priorityColor(_ priority: TaskPriority) -> Color {
        switch priority {
        case .high: return .red
        case .medium: return .orange
        case .low: return .green
        }
    }
}

// MARK: - 今日の課題アイテム
enum TodayTaskItem: Identifiable {
    case swiftData(Task)
    case demo(DemoAssignment)

    var id: String {
        switch self {
        case .swiftData(let task):
            return "task-\(task.id.uuidString)"
        case .demo(let assignment):
            return "demo-\(assignment.id.uuidString)"
        }
    }

    var title: String {
        switch self {
        case .swiftData(let task):
            return task.title
        case .demo(let assignment):
            return assignment.title
        }
    }

    var courseName: String {
        switch self {
        case .swiftData(let task):
            return task.courseName
        case .demo(let assignment):
            return assignment.courseName
        }
    }

    var dueDate: Date {
        switch self {
        case .swiftData(let task):
            return task.dueDate
        case .demo(let assignment):
            return assignment.dueDate
        }
    }

    var priorityColor: Color {
        switch self {
        case .swiftData(let task):
            switch task.priority {
            case .high: return .red
            case .medium: return .orange
            case .low: return .green
            }
        case .demo:
            return .blue  // DemoAssignmentは優先度がないのでデフォルト色
        }
    }
}

#Preview {
    HomeView()
        .modelContainer(for: [Schedule.self, Task.self, Alarm.self], inMemory: true)
        .environment(GoogleAuthManager.shared)
}
