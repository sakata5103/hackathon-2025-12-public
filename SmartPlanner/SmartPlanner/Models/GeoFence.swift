//
//  GeoFence.swift
//  SmartPlanner
//
//  乗り過ごし防止のためのジオフェンス（位置情報フェンス）モデル
//

import Foundation
import SwiftData
import CoreLocation

@Model
final class GeoFence {
    var id: UUID
    var name: String               // 場所名（例: "武蔵野大学", "最寄り駅"）
    var latitude: Double           // 緯度
    var longitude: Double          // 経度
    var radiusMeters: Double       // 通知範囲（メートル）
    var isEnabled: Bool            // 有効/無効
    var notifyOnApproach: Bool     // 接近時に通知するか
    var notificationMessage: String // 通知メッセージ
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        latitude: Double,
        longitude: Double,
        radiusMeters: Double = 500,
        isEnabled: Bool = true,
        notifyOnApproach: Bool = true,
        notificationMessage: String = "まもなく到着します",
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.latitude = latitude
        self.longitude = longitude
        self.radiusMeters = radiusMeters
        self.isEnabled = isEnabled
        self.notifyOnApproach = notifyOnApproach
        self.notificationMessage = notificationMessage
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    /// CoreLocation用の座標を取得
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    /// CoreLocation用のリージョンを作成
    var region: CLCircularRegion {
        let region = CLCircularRegion(
            center: coordinate,
            radius: radiusMeters,
            identifier: id.uuidString
        )
        region.notifyOnEntry = notifyOnApproach
        region.notifyOnExit = false
        return region
    }

    /// 有効/無効を切り替え
    func toggle() {
        isEnabled.toggle()
        updatedAt = Date()
    }
}

// MARK: - プリセット

extension GeoFence {
    /// 武蔵野大学（有明キャンパス）のプリセット
    static func musashinoUniversityAriake() -> GeoFence {
        GeoFence(
            name: "武蔵野大学 有明キャンパス",
            latitude: 35.6329,
            longitude: 139.7897,
            radiusMeters: 500,
            notificationMessage: "まもなく大学に到着します。降りる準備をしましょう。"
        )
    }

    /// 武蔵野大学（武蔵野キャンパス）のプリセット
    static func musashinoUniversityMusashino() -> GeoFence {
        GeoFence(
            name: "武蔵野大学 武蔵野キャンパス",
            latitude: 35.7235,
            longitude: 139.5589,
            radiusMeters: 500,
            notificationMessage: "まもなく大学に到着します。降りる準備をしましょう。"
        )
    }

    /// カスタム駅のプリセット作成
    static func station(name: String, latitude: Double, longitude: Double) -> GeoFence {
        GeoFence(
            name: name,
            latitude: latitude,
            longitude: longitude,
            radiusMeters: 300,
            notificationMessage: "\(name)に近づいています。降りる準備をしましょう。"
        )
    }
}
