//
//  Timetable.swift
//  SmartPlanner
//
//  Created by 濵川桜子 on 2025/12/11.
//

import Foundation
import SwiftData

/// 時間割の1コマを表すモデル
@Model
final class TimetableEntry {
    var id: UUID
    var subjectName: String          // 科目名
    var teacherName: String          // 教師名（任意）
    var room: String                 // 教室（任意）
    var dayOfWeek: Int               // 曜日 (1=月曜, 2=火曜, ... 7=日曜)
    var periodNumber: Int            // 時限 (1, 2, 3...)
    var colorHex: String             // 科目の色（16進数）

    init(
        id: UUID = UUID(),
        subjectName: String,
        teacherName: String = "",
        room: String = "",
        dayOfWeek: Int,
        periodNumber: Int,
        colorHex: String = "007AFF"  // デフォルトは青
    ) {
        self.id = id
        self.subjectName = subjectName
        self.teacherName = teacherName
        self.room = room
        self.dayOfWeek = dayOfWeek
        self.periodNumber = periodNumber
        self.colorHex = colorHex
    }
}

/// 時限の時間設定を表すモデル
@Model
final class PeriodTime {
    var id: UUID
    var periodNumber: Int            // 時限番号
    var startHour: Int               // 開始時（0-23）
    var startMinute: Int             // 開始分（0-59）
    var endHour: Int                 // 終了時（0-23）
    var endMinute: Int               // 終了分（0-59）

    init(
        id: UUID = UUID(),
        periodNumber: Int,
        startHour: Int,
        startMinute: Int,
        endHour: Int,
        endMinute: Int
    ) {
        self.id = id
        self.periodNumber = periodNumber
        self.startHour = startHour
        self.startMinute = startMinute
        self.endHour = endHour
        self.endMinute = endMinute
    }

    var startTimeString: String {
        String(format: "%02d:%02d", startHour, startMinute)
    }

    var endTimeString: String {
        String(format: "%02d:%02d", endHour, endMinute)
    }
}

// MARK: - 曜日のヘルパー
enum Weekday: Int, CaseIterable, Identifiable {
    case monday = 1
    case tuesday = 2
    case wednesday = 3
    case thursday = 4
    case friday = 5
    case saturday = 6
    case sunday = 7

    var id: Int { rawValue }

    var shortName: String {
        switch self {
        case .monday: return "月"
        case .tuesday: return "火"
        case .wednesday: return "水"
        case .thursday: return "木"
        case .friday: return "金"
        case .saturday: return "土"
        case .sunday: return "日"
        }
    }

    var fullName: String {
        switch self {
        case .monday: return "月曜日"
        case .tuesday: return "火曜日"
        case .wednesday: return "水曜日"
        case .thursday: return "木曜日"
        case .friday: return "金曜日"
        case .saturday: return "土曜日"
        case .sunday: return "日曜日"
        }
    }
}

// MARK: - 科目カラーのプリセット
struct SubjectColor {
    static let presets: [(name: String, hex: String)] = [
        ("ブルー", "007AFF"),
        ("グリーン", "34C759"),
        ("オレンジ", "FF9500"),
        ("レッド", "FF3B30"),
        ("パープル", "AF52DE"),
        ("ピンク", "FF2D55"),
        ("イエロー", "FFCC00"),
        ("ティール", "5AC8FA"),
        ("インディゴ", "5856D6"),
        ("ブラウン", "A2845E")
    ]
}
