//
//  GeoFenceSettingsView.swift
//  SmartPlanner
//
//  乗り過ごし防止のジオフェンス設定画面
//

import SwiftUI
import SwiftData
import MapKit

struct GeoFenceSettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(LocationManager.self) private var locationManager
    @Query private var geoFences: [GeoFence]

    @State private var showAddSheet = false
    @State private var showPermissionAlert = false

    var body: some View {
        List {
            // 説明セクション
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "location.circle.fill")
                            .font(.title)
                            .foregroundStyle(.teal)
                        Text("乗り過ごし防止")
                            .font(.headline)
                    }

                    Text("目的地に近づくと通知でお知らせします。電車やバスでの乗り過ごしを防止できます。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 8)
            }

            // 位置情報権限
            Section("位置情報") {
                HStack {
                    Image(systemName: locationManager.hasAlwaysPermission ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                        .foregroundStyle(locationManager.hasAlwaysPermission ? .green : .orange)

                    VStack(alignment: .leading) {
                        Text(locationManager.hasAlwaysPermission ? "バックグラウンド許可済み" : "権限が必要です")
                            .font(.subheadline)

                        if !locationManager.hasAlwaysPermission {
                            Text("「常に許可」に設定すると、アプリを閉じていても通知が届きます")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    Spacer()

                    if !locationManager.hasAlwaysPermission {
                        Button("設定") {
                            locationManager.requestAlwaysAuthorization()
                        }
                        .buttonStyle(.bordered)
                    }
                }
            }

            // ジオフェンス一覧
            Section {
                if geoFences.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "location.slash")
                            .font(.largeTitle)
                            .foregroundStyle(.secondary)
                        Text("ジオフェンスが登録されていません")
                            .foregroundStyle(.secondary)
                        Text("下の「追加」ボタンまたはプリセットから追加してください")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)
                } else {
                    ForEach(geoFences) { geoFence in
                        GeoFenceRowView(geoFence: geoFence)
                    }
                    .onDelete(perform: deleteGeoFences)
                }
            } header: {
                HStack {
                    Text("登録済みジオフェンス")
                    Spacer()
                    Text("\(geoFences.count)件")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            // プリセット追加
            Section("プリセットから追加") {
                Button(action: {
                    addPreset(.musashinoUniversityAriake())
                }) {
                    Label("武蔵野大学 有明キャンパス", systemImage: "building.columns")
                }

                Button(action: {
                    addPreset(.musashinoUniversityMusashino())
                }) {
                    Label("武蔵野大学 武蔵野キャンパス", systemImage: "building.columns")
                }

                Button(action: {
                    showAddSheet = true
                }) {
                    Label("カスタム場所を追加", systemImage: "plus.circle")
                }
            }

            // 監視状態
            if !geoFences.isEmpty {
                Section("監視状態") {
                    HStack {
                        Image(systemName: locationManager.isMonitoringRegions ? "antenna.radiowaves.left.and.right" : "antenna.radiowaves.left.and.right.slash")
                            .foregroundStyle(locationManager.isMonitoringRegions ? .green : .secondary)
                        Text(locationManager.isMonitoringRegions ? "監視中" : "監視停止中")
                        Spacer()

                        Button(locationManager.isMonitoringRegions ? "停止" : "開始") {
                            if locationManager.isMonitoringRegions {
                                locationManager.stopAllMonitoring()
                            } else {
                                locationManager.startMonitoring(geoFences: geoFences)
                            }
                        }
                        .buttonStyle(.bordered)
                    }
                }
            }
        }
        .navigationTitle("ジオフェンス設定")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showAddSheet) {
            AddGeoFenceView()
        }
        .onAppear {
            // 通知権限をリクエスト
            locationManager.requestNotificationPermission()
        }
    }

    private func addPreset(_ geoFence: GeoFence) {
        // 既に同じ名前のものがあれば追加しない
        if geoFences.contains(where: { $0.name == geoFence.name }) {
            return
        }
        modelContext.insert(geoFence)

        // 監視開始
        if locationManager.hasLocationPermission {
            locationManager.startMonitoring(geoFence: geoFence)
        }
    }

    private func deleteGeoFences(at offsets: IndexSet) {
        for index in offsets {
            let geoFence = geoFences[index]
            locationManager.stopMonitoring(geoFence: geoFence)
            modelContext.delete(geoFence)
        }
    }
}

// MARK: - ジオフェンス行
struct GeoFenceRowView: View {
    @Environment(LocationManager.self) private var locationManager
    @Bindable var geoFence: GeoFence

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "mappin.circle.fill")
                    .foregroundStyle(geoFence.isEnabled ? .teal : .secondary)

                Text(geoFence.name)
                    .font(.subheadline)
                    .fontWeight(.medium)

                Spacer()

                Toggle("", isOn: $geoFence.isEnabled)
                    .labelsHidden()
                    .onChange(of: geoFence.isEnabled) { _, newValue in
                        if newValue {
                            locationManager.startMonitoring(geoFence: geoFence)
                        } else {
                            locationManager.stopMonitoring(geoFence: geoFence)
                        }
                    }
            }

            HStack {
                Text("半径: \(Int(geoFence.radiusMeters))m")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer()

                Text(String(format: "%.4f, %.4f", geoFence.latitude, geoFence.longitude))
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - ジオフェンス追加画面
struct AddGeoFenceView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(LocationManager.self) private var locationManager

    @State private var name = ""
    @State private var latitude = ""
    @State private var longitude = ""
    @State private var radiusMeters: Double = 500
    @State private var notificationMessage = "まもなく到着します"

    var isValid: Bool {
        !name.isEmpty &&
        Double(latitude) != nil &&
        Double(longitude) != nil
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("基本情報") {
                    TextField("場所の名前", text: $name)
                        .textInputAutocapitalization(.never)

                    TextField("通知メッセージ", text: $notificationMessage)
                }

                Section("座標") {
                    TextField("緯度（例: 35.6812）", text: $latitude)
                        .keyboardType(.decimalPad)

                    TextField("経度（例: 139.7671）", text: $longitude)
                        .keyboardType(.decimalPad)

                    VStack(alignment: .leading) {
                        Text("通知範囲: \(Int(radiusMeters))m")
                            .font(.caption)
                        Slider(value: $radiusMeters, in: 100...1000, step: 100)
                    }
                }

                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("座標の調べ方", systemImage: "info.circle")
                            .font(.subheadline)
                            .foregroundStyle(.blue)

                        Text("1. Googleマップで目的地を長押し\n2. 表示された座標をコピー\n3. 上のフィールドにペースト")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("ジオフェンスを追加")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("追加") {
                        addGeoFence()
                    }
                    .disabled(!isValid)
                }
            }
        }
    }

    private func addGeoFence() {
        guard let lat = Double(latitude),
              let lng = Double(longitude) else { return }

        let geoFence = GeoFence(
            name: name,
            latitude: lat,
            longitude: lng,
            radiusMeters: radiusMeters,
            notificationMessage: notificationMessage
        )

        modelContext.insert(geoFence)

        // 監視開始
        if locationManager.hasLocationPermission {
            locationManager.startMonitoring(geoFence: geoFence)
        }

        dismiss()
    }
}

#Preview {
    NavigationStack {
        GeoFenceSettingsView()
    }
    .environment(LocationManager.shared)
}
