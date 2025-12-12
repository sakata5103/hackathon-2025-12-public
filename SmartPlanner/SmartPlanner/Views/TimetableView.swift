//
//  TimetableView.swift
//  SmartPlanner
//
//  Created by 濵川桜子 on 2025/12/11.
//

import SwiftUI
import SwiftData

// MARK: - 時間割設定メイン画面
struct TimetableSettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \TimetableEntry.periodNumber) private var entries: [TimetableEntry]
    @Query(sort: \PeriodTime.periodNumber) private var periodTimes: [PeriodTime]
    @Query private var alarms: [Alarm]

    @AppStorage("timetableMaxPeriods") private var maxPeriods = 6
    @AppStorage("timetableShowSaturday") private var showSaturday = false
    @AppStorage("defaultNotifyBefore") private var defaultNotifyBefore = 30
    @AppStorage("timetableAlarmEnabled") private var timetableAlarmEnabled = true

    @State private var showingAddEntry = false
    @State private var showingPeriodTimeSettings = false
    @State private var selectedEntry: TimetableEntry?

    private var weekdays: [Weekday] {
        if showSaturday {
            return [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday]
        } else {
            return [.monday, .tuesday, .wednesday, .thursday, .friday]
        }
    }

    // 時間割連動アラームの数
    private var timetableAlarmCount: Int {
        alarms.filter { $0.alarmType == .timetable }.count
    }

    var body: some View {
        List {
            // 時間割表示
            Section("時間割") {
                TimetableGridView(
                    entries: entries,
                    periodTimes: periodTimes,
                    weekdays: weekdays,
                    maxPeriods: maxPeriods,
                    onTap: { day, period in
                        if let entry = entries.first(where: { $0.dayOfWeek == day && $0.periodNumber == period }) {
                            selectedEntry = entry
                        } else {
                            // 新規追加
                            let newEntry = TimetableEntry(
                                subjectName: "",
                                dayOfWeek: day,
                                periodNumber: period
                            )
                            selectedEntry = newEntry
                        }
                        showingAddEntry = true
                    }
                )
            }

            // 自動アラーム設定
            Section("自動アラーム") {
                Toggle("時間割アラームを有効にする", isOn: $timetableAlarmEnabled)
                    .onChange(of: timetableAlarmEnabled) { _, newValue in
                        if newValue {
                            updateTimetableAlarms()
                        } else {
                            deleteTimetableAlarms()
                        }
                    }

                if timetableAlarmEnabled {
                    HStack {
                        Image(systemName: "bell.fill")
                            .foregroundStyle(.orange)
                        Text("各曜日の最初の授業の\(defaultNotifyBefore)分前にアラーム")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    if timetableAlarmCount > 0 {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                            Text("\(timetableAlarmCount)件のアラームが設定済み")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            // 設定
            Section("表示設定") {
                Stepper("時限数: \(maxPeriods)限", value: $maxPeriods, in: 1...10)

                Toggle("土曜日を表示", isOn: $showSaturday)

                NavigationLink {
                    PeriodTimeSettingsView()
                } label: {
                    HStack {
                        Image(systemName: "clock")
                            .foregroundStyle(.orange)
                        Text("時限の時間設定")
                    }
                }
            }

            // クイックアクション
            Section {
                Button(action: {
                    selectedEntry = nil
                    showingAddEntry = true
                }) {
                    Label("科目を追加", systemImage: "plus.circle")
                }

                if !entries.isEmpty {
                    Button(role: .destructive) {
                        deleteAllEntries()
                    } label: {
                        Label("時間割をすべて削除", systemImage: "trash")
                    }
                }
            }
        }
        .navigationTitle("時間割設定")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingAddEntry, onDismiss: {
            // シートが閉じたらアラームを更新
            if timetableAlarmEnabled {
                updateTimetableAlarms()
            }
        }) {
            if let entry = selectedEntry {
                AddTimetableEntryView(
                    entry: entry,
                    isNew: !entries.contains(where: { $0.id == entry.id }),
                    weekdays: weekdays,
                    maxPeriods: maxPeriods,
                    onSave: {
                        // 保存後にアラーム更新
                        if timetableAlarmEnabled {
                            // 少し遅延させてmodelContextの変更を反映
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                updateTimetableAlarms()
                            }
                        }
                    }
                )
            } else {
                AddTimetableEntryView(
                    entry: nil,
                    isNew: true,
                    weekdays: weekdays,
                    maxPeriods: maxPeriods,
                    onSave: {
                        if timetableAlarmEnabled {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                updateTimetableAlarms()
                            }
                        }
                    }
                )
            }
        }
        .onChange(of: showingAddEntry) { _, newValue in
            if !newValue {
                selectedEntry = nil
            }
        }
        .onAppear {
            initializePeriodTimesIfNeeded()
            // 初回起動時にアラームを更新
            if timetableAlarmEnabled && !entries.isEmpty {
                updateTimetableAlarms()
            }
        }
    }

    private func deleteAllEntries() {
        for entry in entries {
            modelContext.delete(entry)
        }
        // エントリ削除後にアラームも削除
        deleteTimetableAlarms()
    }

    private func deleteTimetableAlarms() {
        let timetableAlarms = alarms.filter { $0.alarmType == .timetable }
        for alarm in timetableAlarms {
            modelContext.delete(alarm)
        }
    }

    private func updateTimetableAlarms() {
        TimetableAlarmService.shared.updateTimetableAlarms(
            entries: entries,
            periodTimes: periodTimes,
            existingAlarms: alarms,
            notifyMinutesBefore: defaultNotifyBefore,
            modelContext: modelContext
        )
    }

    private func initializePeriodTimesIfNeeded() {
        guard periodTimes.isEmpty else { return }

        // デフォルトの時限時間を設定
        let defaultTimes: [(period: Int, startH: Int, startM: Int, endH: Int, endM: Int)] = [
            (1, 8, 50, 9, 40),
            (2, 9, 50, 10, 40),
            (3, 10, 50, 11, 40),
            (4, 11, 50, 12, 40),
            (5, 13, 30, 14, 20),
            (6, 14, 30, 15, 20),
            (7, 15, 30, 16, 20),
            (8, 16, 30, 17, 20),
            (9, 17, 30, 18, 20),
            (10, 18, 30, 19, 20)
        ]

        for time in defaultTimes {
            let periodTime = PeriodTime(
                periodNumber: time.period,
                startHour: time.startH,
                startMinute: time.startM,
                endHour: time.endH,
                endMinute: time.endM
            )
            modelContext.insert(periodTime)
        }
    }
}

// MARK: - 時間割グリッド表示
struct TimetableGridView: View {
    let entries: [TimetableEntry]
    let periodTimes: [PeriodTime]
    let weekdays: [Weekday]
    let maxPeriods: Int
    let onTap: (Int, Int) -> Void

    var body: some View {
        VStack(spacing: 0) {
            // ヘッダー（曜日）
            HStack(spacing: 1) {
                Text("")
                    .frame(width: 30)

                ForEach(weekdays) { day in
                    Text(day.shortName)
                        .font(.caption)
                        .fontWeight(.medium)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(Color(.systemGray5))
                }
            }

            // 時限ごとの行
            ForEach(1...maxPeriods, id: \.self) { period in
                HStack(spacing: 1) {
                    // 時限番号
                    VStack(spacing: 0) {
                        Text("\(period)")
                            .font(.caption)
                            .fontWeight(.medium)
                        if let periodTime = periodTimes.first(where: { $0.periodNumber == period }) {
                            Text(periodTime.startTimeString)
                                .font(.system(size: 8))
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(width: 30)
                    .padding(.vertical, 4)

                    // 各曜日のセル
                    ForEach(weekdays) { day in
                        TimetableCellView(
                            entry: entries.first(where: { $0.dayOfWeek == day.rawValue && $0.periodNumber == period })
                        )
                        .onTapGesture {
                            onTap(day.rawValue, period)
                        }
                    }
                }
            }
        }
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

// MARK: - 時間割セル
struct TimetableCellView: View {
    let entry: TimetableEntry?

    var body: some View {
        Group {
            if let entry = entry {
                VStack(spacing: 2) {
                    Text(entry.subjectName)
                        .font(.caption2)
                        .fontWeight(.medium)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)

                    if !entry.room.isEmpty {
                        Text(entry.room)
                            .font(.system(size: 8))
                            .foregroundStyle(.white.opacity(0.8))
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(4)
                .background(Color(hex: entry.colorHex) ?? .blue)
                .foregroundStyle(.white)
            } else {
                Rectangle()
                    .fill(Color(.systemBackground))
            }
        }
        .frame(height: 50)
    }
}

// MARK: - 科目追加/編集画面
struct AddTimetableEntryView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let entry: TimetableEntry?
    let isNew: Bool
    let weekdays: [Weekday]
    let maxPeriods: Int
    var onSave: (() -> Void)? = nil

    @State private var subjectName: String = ""
    @State private var teacherName: String = ""
    @State private var room: String = ""
    @State private var selectedDay: Int = 1
    @State private var selectedPeriod: Int = 1
    @State private var selectedColorHex: String = "007AFF"

    var body: some View {
        NavigationStack {
            Form {
                Section("科目情報") {
                    TextField("科目名", text: $subjectName)

                    TextField("教師名（任意）", text: $teacherName)

                    TextField("教室（任意）", text: $room)
                }

                Section("時間") {
                    Picker("曜日", selection: $selectedDay) {
                        ForEach(weekdays) { day in
                            Text(day.fullName).tag(day.rawValue)
                        }
                    }

                    Picker("時限", selection: $selectedPeriod) {
                        ForEach(1...maxPeriods, id: \.self) { period in
                            Text("\(period)限目").tag(period)
                        }
                    }
                }

                Section("色") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 12) {
                        ForEach(SubjectColor.presets, id: \.hex) { color in
                            Circle()
                                .fill(Color(hex: color.hex) ?? .blue)
                                .frame(width: 40, height: 40)
                                .overlay(
                                    Circle()
                                        .stroke(Color.primary, lineWidth: selectedColorHex == color.hex ? 3 : 0)
                                )
                                .onTapGesture {
                                    selectedColorHex = color.hex
                                }
                        }
                    }
                    .padding(.vertical, 8)
                }

                if !isNew {
                    Section {
                        Button(role: .destructive) {
                            deleteEntry()
                        } label: {
                            Label("この科目を削除", systemImage: "trash")
                        }
                    }
                }
            }
            .navigationTitle(isNew ? "科目を追加" : "科目を編集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        saveEntry()
                    }
                    .disabled(subjectName.isEmpty)
                }
            }
            .onAppear {
                if let entry = entry {
                    subjectName = entry.subjectName
                    teacherName = entry.teacherName
                    room = entry.room
                    selectedDay = entry.dayOfWeek
                    selectedPeriod = entry.periodNumber
                    selectedColorHex = entry.colorHex
                }
            }
        }
    }

    private func saveEntry() {
        if isNew {
            let newEntry = TimetableEntry(
                subjectName: subjectName,
                teacherName: teacherName,
                room: room,
                dayOfWeek: selectedDay,
                periodNumber: selectedPeriod,
                colorHex: selectedColorHex
            )
            modelContext.insert(newEntry)
        } else if let entry = entry {
            entry.subjectName = subjectName
            entry.teacherName = teacherName
            entry.room = room
            entry.dayOfWeek = selectedDay
            entry.periodNumber = selectedPeriod
            entry.colorHex = selectedColorHex
        }
        onSave?()
        dismiss()
    }

    private func deleteEntry() {
        if let entry = entry {
            modelContext.delete(entry)
        }
        onSave?()
        dismiss()
    }
}

// MARK: - 時限時間設定画面
struct PeriodTimeSettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \PeriodTime.periodNumber) private var periodTimes: [PeriodTime]
    @AppStorage("timetableMaxPeriods") private var maxPeriods = 6

    var body: some View {
        List {
            Section {
                Text("各時限の開始・終了時間を設定できます。時間を変更するとアラームの時刻も自動的に更新されます。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            ForEach(1...maxPeriods, id: \.self) { period in
                if let periodTime = periodTimes.first(where: { $0.periodNumber == period }) {
                    PeriodTimeRowView(periodTime: periodTime)
                }
            }
        }
        .navigationTitle("時限の時間設定")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - 時限時間の行
struct PeriodTimeRowView: View {
    @Bindable var periodTime: PeriodTime
    @State private var showingEditor = false

    var body: some View {
        Button {
            showingEditor = true
        } label: {
            HStack {
                Text("\(periodTime.periodNumber)限目")
                    .fontWeight(.medium)

                Spacer()

                Text("\(periodTime.startTimeString) 〜 \(periodTime.endTimeString)")
                    .foregroundStyle(.secondary)
            }
        }
        .foregroundStyle(.primary)
        .sheet(isPresented: $showingEditor) {
            PeriodTimeEditorView(periodTime: periodTime)
        }
    }
}

// MARK: - 時限時間編集画面
struct PeriodTimeEditorView: View {
    @Bindable var periodTime: PeriodTime
    @Environment(\.dismiss) private var dismiss

    @State private var startDate: Date = Date()
    @State private var endDate: Date = Date()

    var body: some View {
        NavigationStack {
            Form {
                Section("\(periodTime.periodNumber)限目の時間") {
                    DatePicker("開始時間", selection: $startDate, displayedComponents: .hourAndMinute)

                    DatePicker("終了時間", selection: $endDate, displayedComponents: .hourAndMinute)
                }
            }
            .navigationTitle("時間を編集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        saveTime()
                    }
                }
            }
            .onAppear {
                // 既存の時間をDateに変換
                var components = Calendar.current.dateComponents([.year, .month, .day], from: Date())
                components.hour = periodTime.startHour
                components.minute = periodTime.startMinute
                startDate = Calendar.current.date(from: components) ?? Date()

                components.hour = periodTime.endHour
                components.minute = periodTime.endMinute
                endDate = Calendar.current.date(from: components) ?? Date()
            }
        }
    }

    private func saveTime() {
        let calendar = Calendar.current
        periodTime.startHour = calendar.component(.hour, from: startDate)
        periodTime.startMinute = calendar.component(.minute, from: startDate)
        periodTime.endHour = calendar.component(.hour, from: endDate)
        periodTime.endMinute = calendar.component(.minute, from: endDate)
        dismiss()
    }
}

// MARK: - Color拡張（16進数対応）
extension Color {
    init?(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")

        var rgb: UInt64 = 0

        guard Scanner(string: hexSanitized).scanHexInt64(&rgb) else {
            return nil
        }

        self.init(
            red: Double((rgb & 0xFF0000) >> 16) / 255.0,
            green: Double((rgb & 0x00FF00) >> 8) / 255.0,
            blue: Double(rgb & 0x0000FF) / 255.0
        )
    }
}

#Preview {
    NavigationStack {
        TimetableSettingsView()
    }
    .modelContainer(for: [TimetableEntry.self, PeriodTime.self, Alarm.self], inMemory: true)
}
