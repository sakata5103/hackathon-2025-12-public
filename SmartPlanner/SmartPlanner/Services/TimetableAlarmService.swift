//
//  TimetableAlarmService.swift
//  SmartPlanner
//
//  Created by 濵川桜子 on 2025/12/11.
//

import Foundation
import SwiftData

/// 時間割に基づいてアラームを自動生成するサービス
@Observable
final class TimetableAlarmService {
    static let shared = TimetableAlarmService()

    private init() {}

    /// 時間割の変更に基づいてアラームを更新する
    /// - Parameters:
    ///   - entries: 全ての時間割エントリ
    ///   - periodTimes: 全ての時限時間設定
    ///   - existingAlarms: 既存のアラーム
    ///   - notifyMinutesBefore: 何分前に通知するか
    ///   - modelContext: モデルコンテキスト
    func updateTimetableAlarms(
        entries: [TimetableEntry],
        periodTimes: [PeriodTime],
        existingAlarms: [Alarm],
        notifyMinutesBefore: Int,
        modelContext: ModelContext
    ) {
        // 1. 既存の時間割連動アラームを削除
        let timetableAlarms = existingAlarms.filter { $0.alarmType == .timetable }
        for alarm in timetableAlarms {
            modelContext.delete(alarm)
        }

        // 2. 曜日ごとに最初の授業を見つける
        let weekdaysWithClasses = findFirstClassPerWeekday(entries: entries, periodTimes: periodTimes)

        // 3. 各曜日のアラームを作成
        for (weekday, firstClassInfo) in weekdaysWithClasses {
            let alarm = createAlarmForWeekday(
                weekday: weekday,
                firstClassInfo: firstClassInfo,
                notifyMinutesBefore: notifyMinutesBefore
            )
            modelContext.insert(alarm)
        }
    }

    /// 曜日ごとの最初の授業情報を取得
    private func findFirstClassPerWeekday(
        entries: [TimetableEntry],
        periodTimes: [PeriodTime]
    ) -> [Int: (entry: TimetableEntry, periodTime: PeriodTime)] {
        var result: [Int: (entry: TimetableEntry, periodTime: PeriodTime)] = [:]

        // 曜日ごとにグループ化
        let entriesByDay = Dictionary(grouping: entries) { $0.dayOfWeek }

        for (dayOfWeek, dayEntries) in entriesByDay {
            // その曜日で最も早い時限の授業を見つける
            guard let firstEntry = dayEntries.min(by: { $0.periodNumber < $1.periodNumber }),
                  let periodTime = periodTimes.first(where: { $0.periodNumber == firstEntry.periodNumber }) else {
                continue
            }

            result[dayOfWeek] = (entry: firstEntry, periodTime: periodTime)
        }

        return result
    }

    /// 特定の曜日用のアラームを作成
    private func createAlarmForWeekday(
        weekday: Int,  // 1=月曜, 2=火曜, ..., 7=日曜
        firstClassInfo: (entry: TimetableEntry, periodTime: PeriodTime),
        notifyMinutesBefore: Int
    ) -> Alarm {
        let entry = firstClassInfo.entry
        let periodTime = firstClassInfo.periodTime

        // アラーム時刻を計算（授業開始時刻 - 通知分前）
        var alarmHour = periodTime.startHour
        var alarmMinute = periodTime.startMinute - notifyMinutesBefore

        // 分がマイナスになった場合の調整
        while alarmMinute < 0 {
            alarmMinute += 60
            alarmHour -= 1
        }

        // 時がマイナスになった場合（前日になる場合は24時間制で調整）
        if alarmHour < 0 {
            alarmHour += 24
        }

        // Dateを作成（時刻のみを使用）
        var components = Calendar.current.dateComponents([.year, .month, .day], from: Date())
        components.hour = alarmHour
        components.minute = alarmMinute
        components.second = 0
        let alarmTime = Calendar.current.date(from: components) ?? Date()

        // 曜日をAlarmのrepeatDays形式に変換 (Alarm: 0=日曜, 1=月曜... / Timetable: 1=月曜, 2=火曜..., 7=日曜)
        let alarmWeekday: Int
        if weekday == 7 {
            alarmWeekday = 0  // 日曜
        } else {
            alarmWeekday = weekday  // 月曜=1, 火曜=2, ...
        }

        // 曜日名を取得
        let weekdayName = Weekday(rawValue: weekday)?.fullName ?? "\(weekday)曜日"

        return Alarm(
            title: "\(weekdayName)の授業（\(entry.subjectName)）",
            time: alarmTime,
            isEnabled: true,
            repeatDays: [alarmWeekday],  // その曜日のみ繰り返し
            soundName: "default",
            snoozeEnabled: true,
            snoozeDuration: 5,
            alarmType: .timetable,
            linkedScheduleId: nil
        )
    }

    /// 特定の曜日の時間割アラームを取得
    func getAlarmForWeekday(weekday: Int, from alarms: [Alarm]) -> Alarm? {
        let alarmWeekday = weekday == 7 ? 0 : weekday
        return alarms.first { alarm in
            alarm.alarmType == .timetable && alarm.repeatDays.contains(alarmWeekday)
        }
    }
}
