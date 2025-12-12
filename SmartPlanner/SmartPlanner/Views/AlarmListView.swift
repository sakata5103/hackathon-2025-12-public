//
//  AlarmListView.swift
//  SmartPlanner
//
//  Created by 濵川桜子 on 2025/12/10.
//

import SwiftUI
import SwiftData

struct AlarmListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Alarm.time) private var alarms: [Alarm]

    @State private var showingAddSheet = false

    var body: some View {
        NavigationStack {
            List {
                if alarms.isEmpty {
                    ContentUnavailableView(
                        "アラームなし",
                        systemImage: "alarm",
                        description: Text("右上の＋ボタンからアラームを追加してください")
                    )
                } else {
                    ForEach(alarms) { alarm in
                        AlarmRowView(alarm: alarm)
                    }
                    .onDelete(perform: deleteAlarms)
                }
            }
            .navigationTitle("アラーム")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddSheet = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddAlarmView()
            }
        }
    }

    private func deleteAlarms(offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(alarms[index])
        }
    }
}

// MARK: - アラーム行ビュー
struct AlarmRowView: View {
    @Bindable var alarm: Alarm

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                // 時刻
                Text(alarm.time, format: .dateTime.hour().minute())
                    .font(.largeTitle)
                    .fontWeight(.light)
                    .foregroundStyle(alarm.isEnabled ? .primary : .secondary)

                // タイトルと繰り返し
                HStack {
                    Text(alarm.title)
                        .font(.subheadline)
                    Text("・")
                    Text(alarm.repeatDaysText)
                        .font(.subheadline)
                }
                .foregroundStyle(.secondary)

                // タイプ
                if alarm.alarmType != .manual {
                    Text(alarm.alarmType.rawValue)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.purple.opacity(0.2))
                        .foregroundStyle(.purple)
                        .cornerRadius(4)
                }
            }

            Spacer()

            // オン/オフスイッチ
            Toggle("", isOn: $alarm.isEnabled)
                .labelsHidden()
        }
        .padding(.vertical, 8)
    }
}

// MARK: - アラーム追加ビュー
struct AddAlarmView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var title = "アラーム"
    @State private var time = Date()
    @State private var repeatDays: Set<Int> = []
    @State private var snoozeEnabled = true
    @State private var snoozeDuration = 5

    let dayNames = ["日", "月", "火", "水", "木", "金", "土"]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DatePicker(
                        "時刻",
                        selection: $time,
                        displayedComponents: .hourAndMinute
                    )
                    .datePickerStyle(.wheel)
                }

                Section("ラベル") {
                    TextField("アラーム名", text: $title)
                }

                Section("繰り返し") {
                    ForEach(0..<7, id: \.self) { day in
                        Button(action: { toggleDay(day) }) {
                            HStack {
                                Text(fullDayName(day))
                                Spacer()
                                if repeatDays.contains(day) {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(.blue)
                                }
                            }
                        }
                        .foregroundStyle(.primary)
                    }
                }

                Section("スヌーズ") {
                    Toggle("スヌーズを有効にする", isOn: $snoozeEnabled)

                    if snoozeEnabled {
                        Stepper("スヌーズ間隔: \(snoozeDuration)分", value: $snoozeDuration, in: 1...30)
                    }
                }
            }
            .navigationTitle("アラームを追加")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        saveAlarm()
                    }
                }
            }
        }
    }

    private func toggleDay(_ day: Int) {
        if repeatDays.contains(day) {
            repeatDays.remove(day)
        } else {
            repeatDays.insert(day)
        }
    }

    private func fullDayName(_ day: Int) -> String {
        let names = ["日曜日", "月曜日", "火曜日", "水曜日", "木曜日", "金曜日", "土曜日"]
        return names[day]
    }

    private func saveAlarm() {
        let alarm = Alarm(
            title: title,
            time: time,
            isEnabled: true,
            repeatDays: Array(repeatDays).sorted(),
            snoozeEnabled: snoozeEnabled,
            snoozeDuration: snoozeDuration
        )

        modelContext.insert(alarm)
        dismiss()
    }
}

#Preview {
    AlarmListView()
        .modelContainer(for: Alarm.self, inMemory: true)
}
