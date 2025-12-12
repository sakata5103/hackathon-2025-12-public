//
//  Alarm.swift
//  SmartPlanner
//
//  Created by 濵川桜子 on 2025/12/10.
//

import Foundation
import SwiftData

@Model
final class Alarm {
    var id: UUID
    var title: String
    var time: Date
    var isEnabled: Bool
    var repeatDays: [Int] // 0=日曜, 1=月曜, ... 6=土曜
    var soundName: String
    var snoozeEnabled: Bool
    var snoozeDuration: Int // スヌーズ間隔（分）
    var alarmType: AlarmType
    var linkedScheduleId: UUID? // 関連する予定のID
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        title: String = "アラーム",
        time: Date,
        isEnabled: Bool = true,
        repeatDays: [Int] = [],
        soundName: String = "default",
        snoozeEnabled: Bool = true,
        snoozeDuration: Int = 5,
        alarmType: AlarmType = .manual,
        linkedScheduleId: UUID? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.time = time
        self.isEnabled = isEnabled
        self.repeatDays = repeatDays
        self.soundName = soundName
        self.snoozeEnabled = snoozeEnabled
        self.snoozeDuration = snoozeDuration
        self.alarmType = alarmType
        self.linkedScheduleId = linkedScheduleId
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    var repeatDaysText: String {
        if repeatDays.isEmpty {
            return "1回のみ"
        }
        let dayNames = ["日", "月", "火", "水", "木", "金", "土"]
        let sortedDays = repeatDays.sorted()

        // 毎日
        if sortedDays == [0, 1, 2, 3, 4, 5, 6] {
            return "毎日"
        }
        // 平日
        if sortedDays == [1, 2, 3, 4, 5] {
            return "平日"
        }
        // 週末
        if sortedDays == [0, 6] {
            return "週末"
        }

        return sortedDays.map { dayNames[$0] }.joined(separator: " ")
    }
}

enum AlarmType: String, Codable {
    case manual = "手動"
    case schedule = "予定連動"
    case timetable = "時間割連動"
}
