//
//  SettingsView.swift
//  SmartPlanner
//
//  Created by 濵川桜子 on 2025/12/10.
//

import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(GoogleAuthManager.self) private var authManager
    @Environment(MUSCATAuthManager.self) private var muscatAuthManager
    @Environment(LocationManager.self) private var locationManager
    @Environment(\.modelContext) private var modelContext
    @Query private var userSettings: [UserSettings]
    @Query private var geoFences: [GeoFence]
    @AppStorage("defaultNotifyBefore") private var defaultNotifyBefore = 30

    private var currentSettings: UserSettings {
        userSettings.first ?? UserSettings()
    }

    var body: some View {
        NavigationStack {
            List {
                // アカウント連携
                Section("アカウント連携") {
                    NavigationLink {
                        GoogleConnectionView()
                    } label: {
                        HStack {
                            Image(systemName: "graduationcap.fill")
                                .foregroundStyle(.blue)
                                .frame(width: 28)

                            Text("Google Classroom")

                            Spacer()

                            if authManager.isSignedIn {
                                Text("連携中")
                                    .font(.caption)
                                    .foregroundStyle(.green)
                            } else {
                                Text("未連携")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }

                    // MUSCAT連携
                    NavigationLink {
                        MUSCATConnectionView()
                    } label: {
                        HStack {
                            Image(systemName: "building.columns.fill")
                                .foregroundStyle(.purple)
                                .frame(width: 28)

                            Text("MUSCAT")

                            Spacer()

                            if muscatAuthManager.isSignedIn {
                                Text("連携中")
                                    .font(.caption)
                                    .foregroundStyle(.green)
                            } else {
                                Text("未連携")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }

                // 時間割
                Section("時間割") {
                    NavigationLink {
                        TimetableSettingsView()
                    } label: {
                        HStack {
                            Image(systemName: "calendar.badge.clock")
                                .foregroundStyle(.orange)
                                .frame(width: 28)
                            Text("時間割設定")
                        }
                    }
                }

                // アラーム設定（移動時間・身支度時間）
                Section("アラーム設定") {
                    NavigationLink {
                        AlarmSettingsView()
                    } label: {
                        HStack {
                            Image(systemName: "alarm.fill")
                                .foregroundStyle(.green)
                                .frame(width: 28)
                            Text("移動・身支度時間")

                            Spacer()

                            Text("計\(currentSettings.totalPreparationMinutes)分")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                // 乗り過ごし防止（ジオフェンス）
                Section("乗り過ごし防止") {
                    NavigationLink {
                        GeoFenceSettingsView()
                    } label: {
                        HStack {
                            Image(systemName: "location.fill")
                                .foregroundStyle(.teal)
                                .frame(width: 28)
                            Text("ジオフェンス設定")

                            Spacer()

                            let enabledCount = geoFences.filter { $0.isEnabled }.count
                            if enabledCount > 0 {
                                Text("\(enabledCount)件有効")
                                    .font(.caption)
                                    .foregroundStyle(.green)
                            } else {
                                Text("未設定")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }

                // 通知設定
                Section("通知設定") {
                    Stepper("デフォルト通知: \(defaultNotifyBefore)分前", value: $defaultNotifyBefore, in: 0...120, step: 5)

                    NavigationLink {
                        NotificationSettingsView()
                    } label: {
                        HStack {
                            Image(systemName: "bell.fill")
                                .foregroundStyle(.red)
                                .frame(width: 28)
                            Text("通知の詳細設定")
                        }
                    }
                }

                // アプリ情報
                Section("アプリ情報") {
                    HStack {
                        Text("バージョン")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    }

                    NavigationLink {
                        AboutView()
                    } label: {
                        Text("このアプリについて")
                    }
                }
            }
            .navigationTitle("設定")
        }
    }
}

// MARK: - Google連携画面
struct GoogleConnectionView: View {
    @Environment(GoogleAuthManager.self) private var authManager
    @State private var showAddAssignment = false
    @State private var editingAssignment: DemoAssignment?

    var body: some View {
        List {
            // アカウント情報セクション
            Section {
                if authManager.isSignedIn {
                    // 連携中の表示
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "person.circle.fill")
                                .font(.system(size: 50))
                                .foregroundStyle(.blue)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(authManager.demoName)
                                    .font(.headline)
                                Text(authManager.demoEmail)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }

                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                            Text("Google Classroomに連携中（デモ）")
                                .font(.subheadline)
                        }
                    }
                    .padding(.vertical, 8)

                    Button("連携を解除", role: .destructive) {
                        authManager.signOut()
                    }
                } else {
                    // 未連携の表示
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Google Classroomと連携すると、課題を管理できます。")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        Button(action: { authManager.signIn() }) {
                            HStack {
                                Image(systemName: "link")
                                Text("デモアカウントで連携")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundStyle(.white)
                            .cornerRadius(10)
                        }
                    }
                    .padding(.vertical, 8)
                }
            }

            // 連携中の場合、課題管理セクションを表示
            if authManager.isSignedIn {
                // 課題一覧
                Section {
                    if authManager.assignments.isEmpty {
                        VStack(spacing: 8) {
                            Image(systemName: "doc.text")
                                .font(.largeTitle)
                                .foregroundStyle(.secondary)
                            Text("課題がありません")
                                .foregroundStyle(.secondary)
                            Text("「課題を追加」ボタンから追加してください")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                    } else {
                        ForEach(authManager.sortedAssignments) { assignment in
                            AssignmentRowView(assignment: assignment)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    editingAssignment = assignment
                                }
                        }
                        .onDelete { indexSet in
                            // sortedAssignmentsの順序で削除
                            let sorted = authManager.sortedAssignments
                            for index in indexSet {
                                authManager.deleteAssignment(id: sorted[index].id)
                            }
                        }
                    }
                } header: {
                    HStack {
                        Text("課題一覧")
                        Spacer()
                        Text("\(authManager.assignments.count)件")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                // 課題追加ボタン
                Section {
                    Button(action: { showAddAssignment = true }) {
                        Label("課題を追加", systemImage: "plus.circle")
                    }
                }
            }

            // デモモード説明
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Label("デモモードについて", systemImage: "info.circle")
                        .font(.subheadline)
                        .foregroundStyle(.orange)

                    Text("デモ用の固定アカウントで動作しています。課題を手動で追加・編集できます。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }
        }
        .navigationTitle("Google Classroom")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showAddAssignment) {
            AddAssignmentView()
        }
        .sheet(item: $editingAssignment) { assignment in
            EditAssignmentView(assignment: assignment)
        }
    }
}

// MARK: - 課題行表示
struct AssignmentRowView: View {
    let assignment: DemoAssignment

    private var isOverdue: Bool {
        assignment.dueDate < Date()
    }

    private var daysUntilDue: Int {
        Calendar.current.dateComponents([.day], from: Date(), to: assignment.dueDate).day ?? 0
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(assignment.title)
                .font(.subheadline)
                .fontWeight(.medium)

            HStack {
                Text(assignment.courseName)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Color.blue.opacity(0.1))
                    .foregroundStyle(.blue)
                    .cornerRadius(4)

                Spacer()

                HStack(spacing: 4) {
                    Image(systemName: "calendar")
                        .font(.caption2)
                    if isOverdue {
                        Text("期限切れ")
                            .foregroundStyle(.red)
                    } else if daysUntilDue == 0 {
                        Text("今日まで")
                            .foregroundStyle(.orange)
                    } else if daysUntilDue == 1 {
                        Text("明日まで")
                            .foregroundStyle(.orange)
                    } else {
                        Text("\(daysUntilDue)日後")
                    }
                }
                .font(.caption)
                .foregroundStyle(isOverdue ? .red : .secondary)
            }

            if !assignment.description.isEmpty {
                Text(assignment.description)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - 課題追加画面
struct AddAssignmentView: View {
    @Environment(GoogleAuthManager.self) private var authManager
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var courseName = ""
    @State private var dueDate = Calendar.current.date(byAdding: .day, value: 7, to: Date())!
    @State private var description = ""

    var isValid: Bool {
        !title.isEmpty && !courseName.isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("課題情報") {
                    TextField("課題名", text: $title)

                    TextField("科目名", text: $courseName)

                    DatePicker("締切日", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
                }

                Section("詳細（任意）") {
                    TextField("説明", text: $description, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("課題を追加")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("追加") {
                        let assignment = DemoAssignment(
                            title: title,
                            courseName: courseName,
                            dueDate: dueDate,
                            description: description
                        )
                        authManager.addAssignment(assignment)
                        dismiss()
                    }
                    .disabled(!isValid)
                }
            }
        }
    }
}

// MARK: - 課題編集画面
struct EditAssignmentView: View {
    @Environment(GoogleAuthManager.self) private var authManager
    @Environment(\.dismiss) private var dismiss

    let assignment: DemoAssignment

    @State private var title: String = ""
    @State private var courseName: String = ""
    @State private var dueDate: Date = Date()
    @State private var description: String = ""

    var isValid: Bool {
        !title.isEmpty && !courseName.isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("課題情報") {
                    TextField("課題名", text: $title)

                    TextField("科目名", text: $courseName)

                    DatePicker("締切日", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
                }

                Section("詳細（任意）") {
                    TextField("説明", text: $description, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section {
                    Button(role: .destructive) {
                        authManager.deleteAssignment(id: assignment.id)
                        dismiss()
                    } label: {
                        Label("この課題を削除", systemImage: "trash")
                    }
                }
            }
            .navigationTitle("課題を編集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        var updated = assignment
                        updated.title = title
                        updated.courseName = courseName
                        updated.dueDate = dueDate
                        updated.description = description
                        authManager.updateAssignment(updated)
                        dismiss()
                    }
                    .disabled(!isValid)
                }
            }
            .onAppear {
                title = assignment.title
                courseName = assignment.courseName
                dueDate = assignment.dueDate
                description = assignment.description
            }
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(.blue)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                Text(description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - 通知設定画面
struct NotificationSettingsView: View {
    @AppStorage("notificationSound") private var notificationSound = "default"
    @AppStorage("vibrationEnabled") private var vibrationEnabled = true

    var body: some View {
        List {
            Section("通知音") {
                Picker("通知音", selection: $notificationSound) {
                    Text("デフォルト").tag("default")
                    Text("チャイム").tag("chime")
                    Text("ベル").tag("bell")
                    Text("なし").tag("none")
                }
            }

            Section("バイブレーション") {
                Toggle("バイブレーションを有効にする", isOn: $vibrationEnabled)
            }

            Section {
                Button("通知権限を確認") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
            }
        }
        .navigationTitle("通知設定")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - アプリ情報画面
struct AboutView: View {
    var body: some View {
        List {
            Section {
                VStack(spacing: 16) {
                    Image(systemName: "calendar.badge.clock")
                        .font(.system(size: 60))
                        .foregroundStyle(.blue)

                    Text("SmartPlanner")
                        .font(.title)
                        .fontWeight(.bold)

                    Text("予定管理 × 自動目覚ましアプリ")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
            }

            Section("開発者") {
                Text("ことるき")
            }

            Section("機能") {
                Text("• 課題管理とGoogle Classroom連携")
                Text("• 締切通知")
                Text("• 時間割から自動アラーム設定")
            }
            .font(.subheadline)
        }
        .navigationTitle("このアプリについて")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - MUSCAT連携画面
struct MUSCATConnectionView: View {
    @Environment(MUSCATAuthManager.self) private var authManager
    @State private var username = ""
    @State private var password = ""
    @State private var showError = false
    @State private var errorMessage = ""

    var body: some View {
        List {
            if authManager.isSignedIn {
                // 連携中の表示
                Section {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "person.circle.fill")
                                .font(.system(size: 50))
                                .foregroundStyle(.purple)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(authManager.studentName)
                                    .font(.headline)
                                Text("学籍番号: \(authManager.username)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }

                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                            Text("MUSCATに連携中（デモ）")
                                .font(.subheadline)
                        }
                    }
                    .padding(.vertical, 8)

                    Button("連携を解除", role: .destructive) {
                        authManager.signOut()
                    }
                }

                // 課題一覧
                Section {
                    if authManager.assignments.isEmpty {
                        VStack(spacing: 8) {
                            Image(systemName: "doc.text")
                                .font(.largeTitle)
                                .foregroundStyle(.secondary)
                            Text("課題がありません")
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                    } else {
                        ForEach(authManager.assignments) { assignment in
                            MUSCATAssignmentRowView(assignment: assignment)
                        }
                    }
                } header: {
                    HStack {
                        Text("MUSCAT課題")
                        Spacer()
                        Text("\(authManager.assignments.count)件")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            } else {
                // ログイン画面
                Section {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("MUSCATと連携すると、大学の課題を取得できます。")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        TextField("学籍番号", text: $username)
                            .textContentType(.username)
                            .autocapitalization(.none)

                        SecureField("パスワード", text: $password)
                            .textContentType(.password)

                        Button(action: {
                            let success = authManager.signIn(username: username, password: password)
                            if !success {
                                errorMessage = "ログインに失敗しました"
                                showError = true
                            }
                        }) {
                            HStack {
                                Image(systemName: "lock.fill")
                                Text("ログイン（デモ）")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.purple)
                            .foregroundStyle(.white)
                            .cornerRadius(10)
                        }
                        .disabled(username.isEmpty || password.isEmpty)
                    }
                    .padding(.vertical, 8)
                }

                // デモモード説明
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("デモモードについて", systemImage: "info.circle")
                            .font(.subheadline)
                            .foregroundStyle(.orange)

                        Text("任意のID/パスワードでデモログインできます。実際のMUSCAT連携は将来のアップデートで対応予定です。")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .navigationTitle("MUSCAT")
        .navigationBarTitleDisplayMode(.inline)
        .alert("エラー", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
    }
}

struct MUSCATAssignmentRowView: View {
    let assignment: MUSCATAssignment

    private var isOverdue: Bool {
        assignment.dueDate < Date()
    }

    private var daysUntilDue: Int {
        Calendar.current.dateComponents([.day], from: Date(), to: assignment.dueDate).day ?? 0
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(assignment.title)
                    .font(.subheadline)
                    .fontWeight(.medium)

                Spacer()

                Text(assignment.status.rawValue)
                    .font(.caption2)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(statusColor.opacity(0.2))
                    .foregroundStyle(statusColor)
                    .cornerRadius(4)
            }

            HStack {
                Text(assignment.courseName)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Color.purple.opacity(0.1))
                    .foregroundStyle(.purple)
                    .cornerRadius(4)

                Spacer()

                HStack(spacing: 4) {
                    Image(systemName: "calendar")
                        .font(.caption2)
                    if isOverdue {
                        Text("期限切れ")
                            .foregroundStyle(.red)
                    } else if daysUntilDue == 0 {
                        Text("今日まで")
                            .foregroundStyle(.orange)
                    } else {
                        Text("\(daysUntilDue)日後")
                    }
                }
                .font(.caption)
                .foregroundStyle(isOverdue ? .red : .secondary)
            }
        }
        .padding(.vertical, 4)
    }

    private var statusColor: Color {
        switch assignment.status {
        case .pending: return .gray
        case .inProgress: return .blue
        case .completed: return .green
        }
    }
}

// MARK: - アラーム設定画面（移動・身支度時間）
struct AlarmSettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var userSettings: [UserSettings]

    private var settings: UserSettings {
        if let existing = userSettings.first {
            return existing
        } else {
            let newSettings = UserSettings()
            modelContext.insert(newSettings)
            return newSettings
        }
    }

    private var wakeUpTimeExample: String {
        let exampleTime = Calendar.current.date(from: DateComponents(hour: 9, minute: 0))!
        let wakeUpTime = settings.calculateWakeUpTime(for: exampleTime)
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: wakeUpTime)
    }

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text("逆算アラームの設定")
                        .font(.headline)

                    Text("アラーム時刻 = 予定開始時刻 - 移動時間 - 身支度時間")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 8)
            }

            Section("移動時間") {
                HStack {
                    Image(systemName: "tram.fill")
                        .foregroundStyle(.blue)
                        .frame(width: 28)
                    Text("大学までの移動時間")
                    Spacer()
                    Text("\(settings.travelMinutes)分")
                        .foregroundStyle(.secondary)
                }

                Stepper("", value: Binding(
                    get: { settings.travelMinutes },
                    set: { settings.travelMinutes = $0; settings.updatedAt = Date() }
                ), in: 5...180, step: 5)
                .labelsHidden()
            }

            Section("身支度時間") {
                HStack {
                    Image(systemName: "figure.walk")
                        .foregroundStyle(.orange)
                        .frame(width: 28)
                    Text("起床から出発までの時間")
                    Spacer()
                    Text("\(settings.preparationMinutes)分")
                        .foregroundStyle(.secondary)
                }

                Stepper("", value: Binding(
                    get: { settings.preparationMinutes },
                    set: { settings.preparationMinutes = $0; settings.updatedAt = Date() }
                ), in: 5...120, step: 5)
                .labelsHidden()
            }

            Section {
                HStack {
                    Image(systemName: "sum")
                        .foregroundStyle(.green)
                        .frame(width: 28)
                    Text("合計準備時間")
                    Spacer()
                    Text("\(settings.totalPreparationMinutes)分")
                        .font(.headline)
                        .foregroundStyle(.green)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("例: 9:00開始の授業の場合")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text("→ \(wakeUpTimeExample)に起床")
                        .font(.subheadline)
                        .foregroundStyle(.primary)
                }
                .padding(.vertical, 4)
            } header: {
                Text("計算結果")
            }
        }
        .navigationTitle("移動・身支度時間")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    SettingsView()
        .environment(GoogleAuthManager.shared)
        .environment(MUSCATAuthManager.shared)
        .environment(LocationManager.shared)
}
