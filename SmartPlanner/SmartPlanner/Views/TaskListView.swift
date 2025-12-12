//
//  TaskListView.swift
//  SmartPlanner
//
//  Created by 濵川桜子 on 2025/12/10.
//

import SwiftUI
import SwiftData

struct TaskListView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(GoogleAuthManager.self) private var authManager
    @Environment(MUSCATAuthManager.self) private var muscatAuthManager
    @Query(sort: \Task.dueDate) private var tasks: [Task]

    @State private var showingAddSheet = false
    @State private var selectedFilter: TaskStatusFilter = .all
    @State private var editingAssignment: DemoAssignment?

    enum TaskStatusFilter: String, CaseIterable {
        case all = "すべて"
        case pending = "未完了"
        case inProgress = "進行中"
        case completed = "完了"
    }

    // ステータス別にフィルタリングされたタスク
    private var pendingTasks: [Task] {
        tasks.filter { $0.status == .pending }
    }

    private var inProgressTasks: [Task] {
        tasks.filter { $0.status == .inProgress }
    }

    private var completedTasks: [Task] {
        tasks.filter { $0.status == .completed }
    }

    // 外部連携の課題（Google + MUSCAT）
    private var externalAssignments: [ExternalAssignmentItem] {
        var items: [ExternalAssignmentItem] = []

        for assignment in authManager.assignments {
            items.append(.google(assignment))
        }
        for assignment in muscatAuthManager.assignments {
            items.append(.muscat(assignment))
        }

        return items.sorted { $0.dueDate < $1.dueDate }
    }

    var body: some View {
        NavigationStack {
            List {
                // ステータスフィルター
                Section {
                    Picker("フィルター", selection: $selectedFilter) {
                        ForEach(TaskStatusFilter.allCases, id: \.self) { filter in
                            Text(filter.rawValue).tag(filter)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                // 未完了の課題
                if selectedFilter == .all || selectedFilter == .pending {
                    Section {
                        if pendingTasks.isEmpty && (selectedFilter == .pending) {
                            Text("未完了の課題はありません")
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(pendingTasks) { task in
                                TaskRowViewWithStatus(task: task)
                            }
                            .onDelete { offsets in
                                deleteTasks(offsets, from: pendingTasks)
                            }
                        }
                    } header: {
                        HStack {
                            Image(systemName: "circle")
                            Text("未完了 (\(pendingTasks.count))")
                        }
                    }
                }

                // 進行中の課題
                if selectedFilter == .all || selectedFilter == .inProgress {
                    Section {
                        if inProgressTasks.isEmpty && (selectedFilter == .inProgress) {
                            Text("進行中の課題はありません")
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(inProgressTasks) { task in
                                TaskRowViewWithStatus(task: task)
                            }
                            .onDelete { offsets in
                                deleteTasks(offsets, from: inProgressTasks)
                            }
                        }
                    } header: {
                        HStack {
                            Image(systemName: "circle.lefthalf.filled")
                                .foregroundStyle(.blue)
                            Text("進行中 (\(inProgressTasks.count))")
                        }
                    }
                }

                // 完了した課題
                if selectedFilter == .all || selectedFilter == .completed {
                    Section {
                        if completedTasks.isEmpty && (selectedFilter == .completed) {
                            Text("完了した課題はありません")
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(completedTasks) { task in
                                TaskRowViewWithStatus(task: task)
                            }
                            .onDelete { offsets in
                                deleteTasks(offsets, from: completedTasks)
                            }
                        }
                    } header: {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                            Text("完了 (\(completedTasks.count))")
                        }
                    }
                }

                // 外部連携の課題（Google + MUSCAT）
                if selectedFilter == .all && !externalAssignments.isEmpty {
                    Section {
                        ForEach(externalAssignments) { item in
                            switch item {
                            case .google(let assignment):
                                DemoAssignmentRowView(assignment: assignment)
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        editingAssignment = assignment
                                    }
                            case .muscat(let assignment):
                                MUSCATAssignmentRowViewCompact(assignment: assignment)
                            }
                        }
                    } header: {
                        HStack {
                            Image(systemName: "link")
                            Text("外部連携 (\(externalAssignments.count))")
                        }
                    }
                }
            }
            .navigationTitle("課題")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddSheet = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddTaskView()
            }
            .sheet(item: $editingAssignment) { assignment in
                EditDemoAssignmentView(assignment: assignment)
            }
        }
    }

    private func deleteTasks(_ offsets: IndexSet, from taskList: [Task]) {
        for index in offsets {
            modelContext.delete(taskList[index])
        }
    }
}

// MARK: - 外部連携課題アイテム
enum ExternalAssignmentItem: Identifiable {
    case google(DemoAssignment)
    case muscat(MUSCATAssignment)

    var id: String {
        switch self {
        case .google(let assignment):
            return "google-\(assignment.id.uuidString)"
        case .muscat(let assignment):
            return "muscat-\(assignment.id.uuidString)"
        }
    }

    var dueDate: Date {
        switch self {
        case .google(let assignment):
            return assignment.dueDate
        case .muscat(let assignment):
            return assignment.dueDate
        }
    }
}

// MARK: - 統合課題アイテム
enum TaskItem: Identifiable {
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

    var dueDate: Date {
        switch self {
        case .swiftData(let task):
            return task.dueDate
        case .demo(let assignment):
            return assignment.dueDate
        }
    }
}

// MARK: - 課題行ビュー（ステータス管理付き）
struct TaskRowViewWithStatus: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var task: Task

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 12) {
                // ステータスアイコン（タップで変更）
                Menu {
                    ForEach(TaskStatus.allCases, id: \.self) { status in
                        Button(action: {
                            task.updateStatus(status)
                        }) {
                            Label(status.rawValue, systemImage: status.icon)
                        }
                    }
                } label: {
                    Image(systemName: task.status.icon)
                        .font(.title2)
                        .foregroundStyle(statusColor)
                }

                VStack(alignment: .leading, spacing: 4) {
                    // タイトル
                    Text(task.title)
                        .font(.headline)
                        .strikethrough(task.status == .completed)
                        .foregroundStyle(task.status == .completed ? .secondary : .primary)

                    // 科目名
                    if !task.courseName.isEmpty {
                        Text(task.courseName)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    // 締切と推定時間
                    HStack {
                        HStack(spacing: 4) {
                            Image(systemName: "clock")
                            Text(task.dueDate, format: .dateTime.month().day().hour().minute())
                        }
                        .font(.caption)
                        .foregroundStyle(dueDateColor)

                        Spacer()

                        HStack(spacing: 4) {
                            Image(systemName: "hourglass")
                            Text(formatMinutes(task.estimatedMinutes))
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                }
            }

            // ステータスバッジ + 優先度
            HStack {
                // ステータスバッジ
                Text(task.status.rawValue)
                    .font(.caption2)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(statusColor.opacity(0.2))
                    .foregroundStyle(statusColor)
                    .cornerRadius(4)

                // 優先度
                Text(task.priority.rawValue)
                    .font(.caption2)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(priorityColor.opacity(0.2))
                    .foregroundStyle(priorityColor)
                    .cornerRadius(4)

                // ソース
                if task.sourceType == .googleClassroom {
                    Text("Classroom")
                        .font(.caption2)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.blue.opacity(0.2))
                        .foregroundStyle(.blue)
                        .cornerRadius(4)
                } else if task.sourceType == .muscat {
                    Text("MUSCAT")
                        .font(.caption2)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.purple.opacity(0.2))
                        .foregroundStyle(.purple)
                        .cornerRadius(4)
                }
            }
        }
        .padding(.vertical, 4)
    }

    private var statusColor: Color {
        switch task.status {
        case .pending: return .gray
        case .inProgress: return .blue
        case .completed: return .green
        }
    }

    private var dueDateColor: Color {
        if task.status == .completed { return .secondary }

        let now = Date()
        if task.dueDate < now {
            return .red
        } else if task.dueDate < now.addingTimeInterval(24 * 60 * 60) {
            return .orange
        }
        return .secondary
    }

    private var priorityColor: Color {
        switch task.priority {
        case .high: return .red
        case .medium: return .orange
        case .low: return .green
        }
    }

    private func formatMinutes(_ minutes: Int) -> String {
        if minutes < 60 {
            return "\(minutes)分"
        } else {
            let hours = minutes / 60
            let mins = minutes % 60
            return mins > 0 ? "\(hours)時間\(mins)分" : "\(hours)時間"
        }
    }
}

// MARK: - 課題行ビュー（SwiftData）旧バージョン（後方互換性）
struct TaskRowView: View {
    @Environment(\.modelContext) private var modelContext
    let task: Task

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // 完了ボタン
            Button(action: toggleCompletion) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(task.isCompleted ? .green : .gray)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 4) {
                // タイトル
                Text(task.title)
                    .font(.headline)
                    .strikethrough(task.isCompleted)
                    .foregroundStyle(task.isCompleted ? .secondary : .primary)

                // 科目名
                if !task.courseName.isEmpty {
                    Text(task.courseName)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                // 締切と推定時間
                HStack {
                    // 締切
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                        Text(task.dueDate, format: .dateTime.month().day().hour().minute())
                    }
                    .font(.caption)
                    .foregroundStyle(dueDateColor)

                    Spacer()

                    // 推定時間
                    HStack(spacing: 4) {
                        Image(systemName: "hourglass")
                        Text(formatMinutes(task.estimatedMinutes))
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }

                // 優先度
                HStack {
                    Text(task.priority.rawValue)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(priorityColor.opacity(0.2))
                        .foregroundStyle(priorityColor)
                        .cornerRadius(4)

                    if task.sourceType == .googleClassroom {
                        Text("Classroom")
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.blue.opacity(0.2))
                            .foregroundStyle(.blue)
                            .cornerRadius(4)
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }

    private var dueDateColor: Color {
        if task.isCompleted { return .secondary }

        let now = Date()
        if task.dueDate < now {
            return .red
        } else if task.dueDate < now.addingTimeInterval(24 * 60 * 60) {
            return .orange
        }
        return .secondary
    }

    private var priorityColor: Color {
        switch task.priority {
        case .high: return .red
        case .medium: return .orange
        case .low: return .green
        }
    }

    private func toggleCompletion() {
        task.isCompleted.toggle()
        task.completedAt = task.isCompleted ? Date() : nil
        task.updatedAt = Date()
    }

    private func formatMinutes(_ minutes: Int) -> String {
        if minutes < 60 {
            return "\(minutes)分"
        } else {
            let hours = minutes / 60
            let mins = minutes % 60
            return mins > 0 ? "\(hours)時間\(mins)分" : "\(hours)時間"
        }
    }
}

// MARK: - MUSCAT課題行ビュー（コンパクト版）
struct MUSCATAssignmentRowViewCompact: View {
    let assignment: MUSCATAssignment

    private var isOverdue: Bool {
        assignment.dueDate < Date()
    }

    private var daysUntilDue: Int {
        Calendar.current.dateComponents([.day], from: Date(), to: assignment.dueDate).day ?? 0
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: statusIcon)
                .font(.title2)
                .foregroundStyle(statusColor)

            VStack(alignment: .leading, spacing: 4) {
                Text(assignment.title)
                    .font(.headline)

                Text(assignment.courseName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                HStack {
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                        Text(assignment.dueDate, format: .dateTime.month().day().hour().minute())
                    }
                    .font(.caption)
                    .foregroundStyle(isOverdue ? .red : .secondary)

                    Spacer()

                    // MUSCATバッジ
                    Text("MUSCAT")
                        .font(.caption2)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.purple.opacity(0.2))
                        .foregroundStyle(.purple)
                        .cornerRadius(4)
                }
            }
        }
        .padding(.vertical, 4)
    }

    private var statusIcon: String {
        switch assignment.status {
        case .pending: return "circle"
        case .inProgress: return "circle.lefthalf.filled"
        case .completed: return "checkmark.circle.fill"
        }
    }

    private var statusColor: Color {
        switch assignment.status {
        case .pending: return .gray
        case .inProgress: return .blue
        case .completed: return .green
        }
    }
}

// MARK: - DemoAssignment行ビュー
struct DemoAssignmentRowView: View {
    let assignment: DemoAssignment

    private var isOverdue: Bool {
        assignment.dueDate < Date()
    }

    private var dueDateColor: Color {
        let now = Date()
        if assignment.dueDate < now {
            return .red
        } else if assignment.dueDate < now.addingTimeInterval(24 * 60 * 60) {
            return .orange
        }
        return .secondary
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // 未完了アイコン（DemoAssignmentは完了機能なし）
            Image(systemName: "circle")
                .font(.title2)
                .foregroundStyle(.gray)

            VStack(alignment: .leading, spacing: 4) {
                // タイトル
                Text(assignment.title)
                    .font(.headline)

                // 科目名
                Text(assignment.courseName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                // 締切
                HStack {
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                        Text(assignment.dueDate, format: .dateTime.month().day().hour().minute())
                    }
                    .font(.caption)
                    .foregroundStyle(dueDateColor)

                    Spacer()

                    // Google Classroomバッジ
                    Text("Classroom")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.blue.opacity(0.2))
                        .foregroundStyle(.blue)
                        .cornerRadius(4)
                }

                // 説明（あれば）
                if !assignment.description.isEmpty {
                    Text(assignment.description)
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .lineLimit(1)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - DemoAssignment編集ビュー
struct EditDemoAssignmentView: View {
    @Environment(GoogleAuthManager.self) private var authManager
    @Environment(\.dismiss) private var dismiss

    let assignment: DemoAssignment

    @State private var title: String = ""
    @State private var courseName: String = ""
    @State private var dueDate: Date = Date()
    @State private var description: String = ""

    var isValid: Bool {
        !title.isEmpty && !courseName.isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("課題情報") {
                    TextField("課題名", text: $title)
                    TextField("科目名", text: $courseName)
                    DatePicker("締切日", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
                }

                Section("詳細（任意）") {
                    TextField("説明", text: $description, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section {
                    Button(role: .destructive) {
                        authManager.deleteAssignment(id: assignment.id)
                        dismiss()
                    } label: {
                        Label("この課題を削除", systemImage: "trash")
                    }
                }
            }
            .navigationTitle("課題を編集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        var updated = assignment
                        updated.title = title
                        updated.courseName = courseName
                        updated.dueDate = dueDate
                        updated.description = description
                        authManager.updateAssignment(updated)
                        dismiss()
                    }
                    .disabled(!isValid)
                }
            }
            .onAppear {
                title = assignment.title
                courseName = assignment.courseName
                dueDate = assignment.dueDate
                description = assignment.description
            }
        }
    }
}

// MARK: - 課題追加ビュー
struct AddTaskView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var description = ""
    @State private var dueDate = Date()
    @State private var estimatedMinutes = 60
    @State private var priority: TaskPriority = .medium
    @State private var courseName = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("基本情報") {
                    TextField("課題名", text: $title)

                    TextField("説明（任意）", text: $description, axis: .vertical)
                        .lineLimit(3...5)

                    TextField("科目名（任意）", text: $courseName)
                }

                Section("締切") {
                    DatePicker(
                        "締切日時",
                        selection: $dueDate,
                        displayedComponents: [.date, .hourAndMinute]
                    )
                }

                Section("詳細") {
                    Stepper("推定時間: \(formatMinutes(estimatedMinutes))", value: $estimatedMinutes, in: 15...480, step: 15)

                    Picker("優先度", selection: $priority) {
                        ForEach(TaskPriority.allCases, id: \.self) { priority in
                            Text(priority.rawValue).tag(priority)
                        }
                    }
                }
            }
            .navigationTitle("課題を追加")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        saveTask()
                    }
                    .disabled(title.isEmpty)
                }
            }
        }
    }

    private func saveTask() {
        let task = Task(
            title: title,
            taskDescription: description,
            dueDate: dueDate,
            estimatedMinutes: estimatedMinutes,
            priority: priority,
            courseName: courseName
        )

        modelContext.insert(task)
        dismiss()
    }

    private func formatMinutes(_ minutes: Int) -> String {
        if minutes < 60 {
            return "\(minutes)分"
        } else {
            let hours = minutes / 60
            let mins = minutes % 60
            return mins > 0 ? "\(hours)時間\(mins)分" : "\(hours)時間"
        }
    }
}

#Preview {
    TaskListView()
        .modelContainer(for: Task.self, inMemory: true)
        .environment(GoogleAuthManager.shared)
        .environment(MUSCATAuthManager.shared)
}
