//
//  UserSettings.swift
//  SmartPlanner
//
//  移動時間・身支度時間の設定を管理するモデル
//

import Foundation
import SwiftData

@Model
final class UserSettings {
    var id: UUID
    var travelMinutes: Int        // 大学までの移動時間（分）
    var preparationMinutes: Int   // 身支度時間（分）
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        travelMinutes: Int = 30,
        preparationMinutes: Int = 30,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.travelMinutes = travelMinutes
        self.preparationMinutes = preparationMinutes
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    /// 合計の準備時間（移動時間 + 身支度時間）
    var totalPreparationMinutes: Int {
        return travelMinutes + preparationMinutes
    }

    /// 指定した時刻から逆算した起床時刻を計算
    func calculateWakeUpTime(for eventTime: Date) -> Date {
        return eventTime.addingTimeInterval(TimeInterval(-totalPreparationMinutes * 60))
    }

    /// 設定を更新
    func update(travelMinutes: Int? = nil, preparationMinutes: Int? = nil) {
        if let travel = travelMinutes {
            self.travelMinutes = travel
        }
        if let prep = preparationMinutes {
            self.preparationMinutes = prep
        }
        self.updatedAt = Date()
    }
}
