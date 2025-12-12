//
//  MUSCATAuthManager.swift
//  SmartPlanner
//
//  MUSCAT認証管理（デモモード）
//  GoogleAuthManagerと同様のパターンで実装
//

import Foundation

@Observable
final class MUSCATAuthManager {
    static let shared = MUSCATAuthManager()

    private(set) var isSignedIn: Bool = false
    private(set) var username: String = ""
    private(set) var studentName: String = ""

    // デモ用の課題データ
    private(set) var assignments: [MUSCATAssignment] = []

    // UserDefaults キー
    private let isSignedInKey = "muscat_isSignedIn"
    private let usernameKey = "muscat_username"
    private let studentNameKey = "muscat_studentName"
    private let assignmentsKey = "muscat_assignments"

    private init() {
        restorePreviousState()
    }

    // MARK: - 認証メソッド

    /// ログイン（デモモード）
    func signIn(username: String, password: String) -> Bool {
        // デモモード: 任意のID/パスワードでログイン成功
        // 実際の実装ではバックエンドAPIを呼び出す
        self.isSignedIn = true
        self.username = username
        self.studentName = "デモ学生"

        // デモ用のサンプル課題を追加
        if assignments.isEmpty {
            addDemoAssignments()
        }

        saveState()
        return true
    }

    /// ログアウト
    func signOut() {
        isSignedIn = false
        username = ""
        studentName = ""
        assignments = []

        UserDefaults.standard.removeObject(forKey: isSignedInKey)
        UserDefaults.standard.removeObject(forKey: usernameKey)
        UserDefaults.standard.removeObject(forKey: studentNameKey)
        UserDefaults.standard.removeObject(forKey: assignmentsKey)
    }

    // MARK: - 課題管理

    /// 課題を追加
    func addAssignment(_ assignment: MUSCATAssignment) {
        assignments.append(assignment)
        saveAssignments()
    }

    /// 課題を更新
    func updateAssignment(_ assignment: MUSCATAssignment) {
        if let index = assignments.firstIndex(where: { $0.id == assignment.id }) {
            assignments[index] = assignment
            saveAssignments()
        }
    }

    /// 課題を削除
    func deleteAssignment(_ id: UUID) {
        assignments.removeAll { $0.id == id }
        saveAssignments()
    }

    // MARK: - Private Methods

    private func restorePreviousState() {
        isSignedIn = UserDefaults.standard.bool(forKey: isSignedInKey)
        username = UserDefaults.standard.string(forKey: usernameKey) ?? ""
        studentName = UserDefaults.standard.string(forKey: studentNameKey) ?? ""

        if let data = UserDefaults.standard.data(forKey: assignmentsKey),
           let decoded = try? JSONDecoder().decode([MUSCATAssignment].self, from: data) {
            assignments = decoded
        }
    }

    private func saveState() {
        UserDefaults.standard.set(isSignedIn, forKey: isSignedInKey)
        UserDefaults.standard.set(username, forKey: usernameKey)
        UserDefaults.standard.set(studentName, forKey: studentNameKey)
        saveAssignments()
    }

    private func saveAssignments() {
        if let encoded = try? JSONEncoder().encode(assignments) {
            UserDefaults.standard.set(encoded, forKey: assignmentsKey)
        }
    }

    private func addDemoAssignments() {
        let calendar = Calendar.current
        let now = Date()

        assignments = [
            MUSCATAssignment(
                title: "プログラミング演習 レポート提出",
                courseName: "プログラミング演習I",
                dueDate: calendar.date(byAdding: .day, value: 3, to: now)!,
                description: "第5回の課題をMUSCATで提出"
            ),
            MUSCATAssignment(
                title: "英語リーディング 課題",
                courseName: "英語I",
                dueDate: calendar.date(byAdding: .day, value: 5, to: now)!,
                description: "教科書Chapter 3の問題を解く"
            ),
            MUSCATAssignment(
                title: "データサイエンス入門 小テスト",
                courseName: "データサイエンス入門",
                dueDate: calendar.date(byAdding: .day, value: 7, to: now)!,
                description: "オンライン小テスト（30分）"
            )
        ]
        saveAssignments()
    }
}

// MARK: - MUSCAT課題モデル

struct MUSCATAssignment: Identifiable, Codable {
    var id: UUID
    var title: String
    var courseName: String
    var dueDate: Date
    var description: String
    var status: MUSCATAssignmentStatus

    init(
        id: UUID = UUID(),
        title: String,
        courseName: String,
        dueDate: Date,
        description: String = "",
        status: MUSCATAssignmentStatus = .pending
    ) {
        self.id = id
        self.title = title
        self.courseName = courseName
        self.dueDate = dueDate
        self.description = description
        self.status = status
    }
}

enum MUSCATAssignmentStatus: String, Codable, CaseIterable {
    case pending = "未完了"
    case inProgress = "進行中"
    case completed = "完了"
}
