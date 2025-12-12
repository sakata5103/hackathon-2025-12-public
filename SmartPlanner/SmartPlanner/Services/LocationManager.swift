//
//  LocationManager.swift
//  SmartPlanner
//
//  CoreLocation統合 - ジオフェンス監視と位置情報管理
//

import Foundation
import CoreLocation
import UserNotifications

@Observable
final class LocationManager: NSObject {
    static let shared = LocationManager()

    private let locationManager = CLLocationManager()

    // 状態
    private(set) var authorizationStatus: CLAuthorizationStatus = .notDetermined
    private(set) var currentLocation: CLLocation?
    private(set) var isMonitoringRegions: Bool = false

    // 監視中のジオフェンス
    private(set) var monitoredGeoFences: [String: GeoFence] = [:]

    private override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        // ジオフェンスはシステムが監視するため、バックグラウンド更新設定は不要
        authorizationStatus = locationManager.authorizationStatus
    }

    // MARK: - 権限リクエスト

    /// 位置情報権限をリクエスト（使用中のみ）
    func requestWhenInUseAuthorization() {
        locationManager.requestWhenInUseAuthorization()
    }

    /// 位置情報権限をリクエスト（常に許可）
    func requestAlwaysAuthorization() {
        locationManager.requestAlwaysAuthorization()
    }

    /// 権限状態を確認
    var hasLocationPermission: Bool {
        switch authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse:
            return true
        default:
            return false
        }
    }

    /// バックグラウンド権限があるか
    var hasAlwaysPermission: Bool {
        return authorizationStatus == .authorizedAlways
    }

    // MARK: - ジオフェンス監視

    /// ジオフェンスの監視を開始
    func startMonitoring(geoFence: GeoFence) {
        guard CLLocationManager.isMonitoringAvailable(for: CLCircularRegion.self) else {
            print("ジオフェンス監視はこのデバイスでサポートされていません")
            return
        }

        guard hasLocationPermission else {
            print("位置情報の権限がありません")
            requestAlwaysAuthorization()
            return
        }

        let region = geoFence.region
        locationManager.startMonitoring(for: region)
        monitoredGeoFences[geoFence.id.uuidString] = geoFence
        isMonitoringRegions = true

        print("ジオフェンス監視開始: \(geoFence.name)")
    }

    /// ジオフェンスの監視を停止
    func stopMonitoring(geoFence: GeoFence) {
        let region = geoFence.region
        locationManager.stopMonitoring(for: region)
        monitoredGeoFences.removeValue(forKey: geoFence.id.uuidString)

        if monitoredGeoFences.isEmpty {
            isMonitoringRegions = false
        }

        print("ジオフェンス監視停止: \(geoFence.name)")
    }

    /// すべてのジオフェンス監視を停止
    func stopAllMonitoring() {
        for region in locationManager.monitoredRegions {
            locationManager.stopMonitoring(for: region)
        }
        monitoredGeoFences.removeAll()
        isMonitoringRegions = false

        print("すべてのジオフェンス監視を停止")
    }

    /// 複数のジオフェンスを監視開始
    func startMonitoring(geoFences: [GeoFence]) {
        for geoFence in geoFences where geoFence.isEnabled {
            startMonitoring(geoFence: geoFence)
        }
    }

    // MARK: - 通知

    /// ローカル通知を送信
    private func sendNotification(for geoFence: GeoFence) {
        let content = UNMutableNotificationContent()
        content.title = "まもなく到着"
        content.body = geoFence.notificationMessage
        content.sound = .default
        content.categoryIdentifier = "GEOFENCE_ALERT"

        let request = UNNotificationRequest(
            identifier: "geofence_\(geoFence.id.uuidString)",
            content: content,
            trigger: nil // 即座に送信
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("通知送信エラー: \(error)")
            } else {
                print("通知送信: \(geoFence.name)")
            }
        }
    }

    /// 通知権限をリクエスト
    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(
            options: [.alert, .sound, .badge]
        ) { granted, error in
            if let error = error {
                print("通知権限エラー: \(error)")
            }
            print("通知権限: \(granted ? "許可" : "拒否")")
        }
    }
}

// MARK: - CLLocationManagerDelegate

extension LocationManager: CLLocationManagerDelegate {

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus

        switch authorizationStatus {
        case .authorizedAlways:
            print("位置情報: 常に許可")
        case .authorizedWhenInUse:
            print("位置情報: 使用中のみ許可")
        case .denied:
            print("位置情報: 拒否")
        case .restricted:
            print("位置情報: 制限")
        case .notDetermined:
            print("位置情報: 未決定")
        @unknown default:
            print("位置情報: 不明")
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        currentLocation = locations.last
    }

    func locationManager(_ manager: CLLocationManager, didEnterRegion region: CLRegion) {
        guard let circularRegion = region as? CLCircularRegion else { return }

        print("ジオフェンスに入りました: \(region.identifier)")

        // 対応するGeoFenceを取得して通知
        if let geoFence = monitoredGeoFences[region.identifier],
           geoFence.notifyOnApproach {
            sendNotification(for: geoFence)
        }
    }

    func locationManager(_ manager: CLLocationManager, didExitRegion region: CLRegion) {
        print("ジオフェンスを出ました: \(region.identifier)")
    }

    func locationManager(_ manager: CLLocationManager, monitoringDidFailFor region: CLRegion?, withError error: Error) {
        print("ジオフェンス監視エラー: \(error.localizedDescription)")
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("位置情報エラー: \(error.localizedDescription)")
    }
}
