//
//  Task.swift
//  SmartPlanner
//
//  Created by 濵川桜子 on 2025/12/10.
//

import Foundation
import SwiftData

@Model
final class Task {
    var id: UUID
    var title: String
    var taskDescription: String
    var dueDate: Date
    var estimatedMinutes: Int // 推定所要時間（分）
    var priority: TaskPriority
    var status: TaskStatus // 未完了/進行中/完了
    var isCompleted: Bool // 後方互換性のため残す
    var completedAt: Date?
    var courseName: String // 科目名
    var sourceType: TaskSourceType // 手動入力 or Google Classroom or MUSCAT
    var externalId: String? // Google ClassroomまたはMUSCATのID
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        taskDescription: String = "",
        dueDate: Date,
        estimatedMinutes: Int = 60,
        priority: TaskPriority = .medium,
        status: TaskStatus = .pending,
        isCompleted: Bool = false,
        completedAt: Date? = nil,
        courseName: String = "",
        sourceType: TaskSourceType = .manual,
        externalId: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.taskDescription = taskDescription
        self.dueDate = dueDate
        self.estimatedMinutes = estimatedMinutes
        self.priority = priority
        self.status = status
        self.isCompleted = isCompleted
        self.completedAt = completedAt
        self.courseName = courseName
        self.sourceType = sourceType
        self.externalId = externalId
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    /// ステータスを更新し、関連フィールドも同期
    func updateStatus(_ newStatus: TaskStatus) {
        self.status = newStatus
        self.updatedAt = Date()

        switch newStatus {
        case .completed:
            self.isCompleted = true
            self.completedAt = Date()
        case .pending, .inProgress:
            self.isCompleted = false
            self.completedAt = nil
        }
    }
}

enum TaskPriority: String, Codable, CaseIterable {
    case low = "低"
    case medium = "中"
    case high = "高"

    var color: String {
        switch self {
        case .low: return "green"
        case .medium: return "orange"
        case .high: return "red"
        }
    }
}

enum TaskSourceType: String, Codable {
    case manual = "手動"
    case googleClassroom = "Google Classroom"
    case muscat = "MUSCAT"
}

enum TaskStatus: String, Codable, CaseIterable {
    case pending = "未完了"
    case inProgress = "進行中"
    case completed = "完了"

    var color: String {
        switch self {
        case .pending: return "gray"
        case .inProgress: return "blue"
        case .completed: return "green"
        }
    }

    var icon: String {
        switch self {
        case .pending: return "circle"
        case .inProgress: return "circle.lefthalf.filled"
        case .completed: return "checkmark.circle.fill"
        }
    }
}
