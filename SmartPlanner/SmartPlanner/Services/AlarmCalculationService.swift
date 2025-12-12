//
//  AlarmCalculationService.swift
//  SmartPlanner
//
//  移動時間・身支度時間を考慮したアラーム時刻計算サービス
//

import Foundation

struct AlarmCalculationService {

    /// 指定した予定時刻から起床時刻を逆算
    /// - Parameters:
    ///   - eventTime: 予定の開始時刻
    ///   - travelMinutes: 移動時間（分）
    ///   - preparationMinutes: 身支度時間（分）
    /// - Returns: 計算された起床時刻
    static func calculateWakeUpTime(
        eventTime: Date,
        travelMinutes: Int,
        preparationMinutes: Int
    ) -> Date {
        let totalMinutes = travelMinutes + preparationMinutes
        return eventTime.addingTimeInterval(TimeInterval(-totalMinutes * 60))
    }

    /// UserSettingsを使用して起床時刻を計算
    static func calculateWakeUpTime(
        eventTime: Date,
        settings: UserSettings
    ) -> Date {
        return calculateWakeUpTime(
            eventTime: eventTime,
            travelMinutes: settings.travelMinutes,
            preparationMinutes: settings.preparationMinutes
        )
    }

    /// 時間割の最初の授業から起床時刻を計算
    /// - Parameters:
    ///   - periodTime: 時限の開始時間
    ///   - travelMinutes: 移動時間（分）
    ///   - preparationMinutes: 身支度時間（分）
    /// - Returns: 計算された起床時刻（時と分）
    static func calculateWakeUpTimeComponents(
        periodStartHour: Int,
        periodStartMinute: Int,
        travelMinutes: Int,
        preparationMinutes: Int
    ) -> (hour: Int, minute: Int) {
        let totalMinutes = travelMinutes + preparationMinutes

        var alarmMinute = periodStartMinute - (totalMinutes % 60)
        var alarmHour = periodStartHour - (totalMinutes / 60)

        // 分がマイナスになった場合の調整
        while alarmMinute < 0 {
            alarmMinute += 60
            alarmHour -= 1
        }

        // 時がマイナスになった場合（前日）の調整
        if alarmHour < 0 {
            alarmHour += 24
        }

        return (hour: alarmHour, minute: alarmMinute)
    }

    /// 起床時刻から出発時刻を計算
    static func calculateDepartureTime(
        wakeUpTime: Date,
        preparationMinutes: Int
    ) -> Date {
        return wakeUpTime.addingTimeInterval(TimeInterval(preparationMinutes * 60))
    }

    /// 出発時刻から到着時刻を計算
    static func calculateArrivalTime(
        departureTime: Date,
        travelMinutes: Int
    ) -> Date {
        return departureTime.addingTimeInterval(TimeInterval(travelMinutes * 60))
    }

    /// タイムラインの計算（起床〜到着まで）
    static func calculateTimeline(
        eventTime: Date,
        travelMinutes: Int,
        preparationMinutes: Int
    ) -> AlarmTimeline {
        let wakeUpTime = calculateWakeUpTime(
            eventTime: eventTime,
            travelMinutes: travelMinutes,
            preparationMinutes: preparationMinutes
        )
        let departureTime = calculateDepartureTime(
            wakeUpTime: wakeUpTime,
            preparationMinutes: preparationMinutes
        )

        return AlarmTimeline(
            wakeUpTime: wakeUpTime,
            departureTime: departureTime,
            arrivalTime: eventTime,
            travelMinutes: travelMinutes,
            preparationMinutes: preparationMinutes
        )
    }
}

/// アラームタイムライン（起床〜到着までの時系列）
struct AlarmTimeline {
    let wakeUpTime: Date       // 起床時刻
    let departureTime: Date    // 出発時刻
    let arrivalTime: Date      // 到着予定時刻
    let travelMinutes: Int     // 移動時間
    let preparationMinutes: Int // 身支度時間

    var totalMinutes: Int {
        return travelMinutes + preparationMinutes
    }

    /// フォーマットされた時刻文字列
    func formattedWakeUpTime(style: DateFormatter.Style = .short) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = style
        formatter.dateStyle = .none
        return formatter.string(from: wakeUpTime)
    }

    func formattedDepartureTime(style: DateFormatter.Style = .short) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = style
        formatter.dateStyle = .none
        return formatter.string(from: departureTime)
    }
}
