//
//  GoogleAuthManager.swift
//  SmartPlanner
//
//  Created by 濵川桜子 on 2025/12/10.
//

import Foundation
import SwiftUI

/// Google Classroom連携のデモ用マネージャー
/// 固定のデモアカウントと手動で追加した課題を管理します
@Observable
final class GoogleAuthManager {
    static let shared = GoogleAuthManager()

    // MARK: - デモアカウント（固定）
    let demoEmail = "demo.student@school.example.com"
    let demoName = "デモ学生"

    // MARK: - プロパティ
    private(set) var isSignedIn: Bool = false

    // 手動で追加した課題リスト
    private(set) var assignments: [DemoAssignment] = []

    // UserDefaultsのキー
    private let isSignedInKey = "googleIsSignedIn"
    private let assignmentsKey = "googleAssignments"

    private init() {
        // 保存された状態を復元
        restorePreviousState()
    }

    // MARK: - 状態の復元
    private func restorePreviousState() {
        isSignedIn = UserDefaults.standard.bool(forKey: isSignedInKey)

        // 保存された課題を復元
        if let data = UserDefaults.standard.data(forKey: assignmentsKey),
           let decoded = try? JSONDecoder().decode([DemoAssignment].self, from: data) {
            assignments = decoded
        }
    }

    // MARK: - サインイン（デモ）
    func signIn() {
        isSignedIn = true
        UserDefaults.standard.set(true, forKey: isSignedInKey)
    }

    // MARK: - サインアウト
    func signOut() {
        isSignedIn = false
        UserDefaults.standard.set(false, forKey: isSignedInKey)
        // 課題データは保持（再ログイン時に復元される）
    }

    // MARK: - 課題管理
    func addAssignment(_ assignment: DemoAssignment) {
        assignments.append(assignment)
        saveAssignments()
    }

    func updateAssignment(_ assignment: DemoAssignment) {
        if let index = assignments.firstIndex(where: { $0.id == assignment.id }) {
            assignments[index] = assignment
            saveAssignments()
        }
    }

    func deleteAssignment(id: UUID) {
        assignments.removeAll { $0.id == id }
        saveAssignments()
    }

    func deleteAssignment(at indexSet: IndexSet) {
        assignments.remove(atOffsets: indexSet)
        saveAssignments()
    }

    private func saveAssignments() {
        if let encoded = try? JSONEncoder().encode(assignments) {
            UserDefaults.standard.set(encoded, forKey: assignmentsKey)
        }
    }

    // MARK: - 課題を期日順でソート
    var sortedAssignments: [DemoAssignment] {
        assignments.sorted { $0.dueDate < $1.dueDate }
    }
}

// MARK: - デモ課題データ構造
struct DemoAssignment: Identifiable, Codable {
    var id = UUID()
    var title: String
    var courseName: String
    var dueDate: Date
    var description: String

    init(id: UUID = UUID(), title: String, courseName: String, dueDate: Date, description: String = "") {
        self.id = id
        self.title = title
        self.courseName = courseName
        self.dueDate = dueDate
        self.description = description
    }
}
