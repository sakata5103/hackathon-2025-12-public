//
//  ScheduleView.swift
//  SmartPlanner
//
//  Created by 濵川桜子 on 2025/12/10.
//

import SwiftUI
import SwiftData

struct ScheduleView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Schedule.startDate) private var schedules: [Schedule]

    @State private var selectedDate = Date()
    @State private var showingAddSheet = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // カレンダー
                DatePicker(
                    "日付を選択",
                    selection: $selectedDate,
                    displayedComponents: .date
                )
                .datePickerStyle(.graphical)
                .padding()

                Divider()

                // 選択した日の予定一覧
                List {
                    let daySchedules = schedulesForDate(selectedDate)

                    if daySchedules.isEmpty {
                        ContentUnavailableView(
                            "予定なし",
                            systemImage: "calendar.badge.exclamationmark",
                            description: Text("この日の予定はありません")
                        )
                    } else {
                        ForEach(daySchedules) { schedule in
                            ScheduleRowView(schedule: schedule)
                        }
                        .onDelete(perform: deleteSchedules)
                    }
                }
                .listStyle(.plain)
            }
            .navigationTitle("スケジュール")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddSheet = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddScheduleView(selectedDate: selectedDate)
            }
        }
    }

    private func schedulesForDate(_ date: Date) -> [Schedule] {
        let calendar = Calendar.current
        return schedules.filter { schedule in
            calendar.isDate(schedule.startDate, inSameDayAs: date)
        }
    }

    private func deleteSchedules(offsets: IndexSet) {
        let daySchedules = schedulesForDate(selectedDate)
        for index in offsets {
            modelContext.delete(daySchedules[index])
        }
    }
}

// MARK: - 予定行ビュー
struct ScheduleRowView: View {
    let schedule: Schedule

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(schedule.title)
                .font(.headline)

            HStack {
                Image(systemName: "clock")
                    .font(.caption)

                if schedule.isAllDay {
                    Text("終日")
                } else {
                    Text("\(schedule.startDate, format: .dateTime.hour().minute()) - \(schedule.endDate, format: .dateTime.hour().minute())")
                }
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)

            if !schedule.location.isEmpty {
                HStack {
                    Image(systemName: "location")
                        .font(.caption)
                    Text(schedule.location)
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }

            if !schedule.scheduleDescription.isEmpty {
                Text(schedule.scheduleDescription)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - 予定追加ビュー
struct AddScheduleView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let selectedDate: Date

    @State private var title = ""
    @State private var description = ""
    @State private var startTime = Date()
    @State private var endTime = Date()
    @State private var location = ""
    @State private var isAllDay = false
    @State private var notifyBefore = 30

    let notifyOptions = [0, 5, 10, 15, 30, 60, 120]

    var body: some View {
        NavigationStack {
            Form {
                Section("基本情報") {
                    TextField("タイトル", text: $title)

                    TextField("説明（任意）", text: $description, axis: .vertical)
                        .lineLimit(3...5)
                }

                Section("日時") {
                    Toggle("終日", isOn: $isAllDay)

                    DatePicker(
                        "開始",
                        selection: $startTime,
                        displayedComponents: isAllDay ? .date : [.date, .hourAndMinute]
                    )

                    if !isAllDay {
                        DatePicker(
                            "終了",
                            selection: $endTime,
                            displayedComponents: [.date, .hourAndMinute]
                        )
                    }
                }

                Section("場所") {
                    TextField("場所（任意）", text: $location)
                }

                Section("通知") {
                    Picker("通知タイミング", selection: $notifyBefore) {
                        Text("なし").tag(0)
                        Text("5分前").tag(5)
                        Text("10分前").tag(10)
                        Text("15分前").tag(15)
                        Text("30分前").tag(30)
                        Text("1時間前").tag(60)
                        Text("2時間前").tag(120)
                    }
                }
            }
            .navigationTitle("予定を追加")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        saveSchedule()
                    }
                    .disabled(title.isEmpty)
                }
            }
            .onAppear {
                // 選択した日付の時刻を設定
                let calendar = Calendar.current
                var components = calendar.dateComponents([.year, .month, .day], from: selectedDate)
                components.hour = 9
                components.minute = 0
                startTime = calendar.date(from: components) ?? selectedDate

                components.hour = 10
                endTime = calendar.date(from: components) ?? selectedDate
            }
        }
    }

    private func saveSchedule() {
        let schedule = Schedule(
            title: title,
            scheduleDescription: description,
            startDate: startTime,
            endDate: isAllDay ? startTime : endTime,
            location: location,
            isAllDay: isAllDay,
            notifyBefore: notifyBefore
        )

        modelContext.insert(schedule)
        dismiss()
    }
}

#Preview {
    ScheduleView()
        .modelContainer(for: Schedule.self, inMemory: true)
}
