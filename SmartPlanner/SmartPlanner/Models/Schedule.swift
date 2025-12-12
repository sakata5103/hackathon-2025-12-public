//
//  Schedule.swift
//  SmartPlanner
//
//  Created by 濵川桜子 on 2025/12/10.
//

import Foundation
import SwiftData

@Model
final class Schedule {
    var id: UUID
    var title: String
    var scheduleDescription: String
    var startDate: Date
    var endDate: Date
    var location: String
    var isAllDay: Bool
    var notifyBefore: Int // 何分前に通知するか
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        scheduleDescription: String = "",
        startDate: Date,
        endDate: Date,
        location: String = "",
        isAllDay: Bool = false,
        notifyBefore: Int = 30,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.scheduleDescription = scheduleDescription
        self.startDate = startDate
        self.endDate = endDate
        self.location = location
        self.isAllDay = isAllDay
        self.notifyBefore = notifyBefore
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
