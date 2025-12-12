# SmartPlanner アーキテクチャ

## 概要

SmartPlanner は SwiftUI + SwiftData を使用した iOS アプリケーションです。

## アーキテクチャ図

```
┌─────────────────────────────────────────────────────────────┐
│                      SmartPlannerApp                        │
│                    (エントリーポイント)                       │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                       MainTabView                           │
│                    (タブナビゲーション)                       │
└─────────────────────────────────────────────────────────────┘
         │           │           │           │           │
         ▼           ▼           ▼           ▼           ▼
    ┌─────────┐ ┌─────────┐ ┌─────────┐ ┌─────────┐ ┌─────────┐
    │  Home   │ │Schedule │ │  Task   │ │  Alarm  │ │Settings │
    │  View   │ │  View   │ │  View   │ │  View   │ │  View   │
    └─────────┘ └─────────┘ └─────────┘ └─────────┘ └─────────┘
         │           │           │           │           │
         └───────────┴───────────┴───────────┴───────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                     Services Layer                          │
├─────────────┬─────────────┬─────────────┬──────────────────┤
│  Google     │   MUSCAT    │  Timetable  │   Location       │
│  Auth       │   Auth      │  Alarm      │   Manager        │
│  Manager    │   Manager   │  Service    │                  │
└─────────────┴─────────────┴─────────────┴──────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                      SwiftData                              │
│                   (ModelContainer)                          │
├─────────┬─────────┬─────────┬─────────┬─────────┬─────────┤
│Schedule │  Task   │  Alarm  │Timetable│  User   │GeoFence │
│         │         │         │  Entry  │Settings │         │
└─────────┴─────────┴─────────┴─────────┴─────────┴─────────┘
```

## レイヤー構成

### 1. プレゼンテーション層 (Views/)

SwiftUI を使用した画面コンポーネント。

| ファイル | 説明 |
|---------|------|
| `MainTabView.swift` | タブバーコンテナ |
| `HomeView.swift` | ホーム画面 |
| `ScheduleView.swift` | スケジュール画面 |
| `TaskListView.swift` | 課題一覧画面 |
| `AlarmListView.swift` | アラーム一覧画面 |
| `SettingsView.swift` | 設定画面 |
| `TimetableView.swift` | 時間割設定画面 |
| `GeoFenceSettingsView.swift` | ジオフェンス設定画面 |

### 2. サービス層 (Services/)

ビジネスロジックと外部連携を担当。

| ファイル | 説明 | パターン |
|---------|------|---------|
| `GoogleAuthManager.swift` | Google認証（デモ） | Singleton + @Observable |
| `MUSCATAuthManager.swift` | MUSCAT認証（デモ） | Singleton + @Observable |
| `TimetableAlarmService.swift` | 時間割アラーム生成 | Static methods |
| `AlarmCalculationService.swift` | アラーム時刻計算 | Static methods |
| `LocationManager.swift` | 位置情報・ジオフェンス | Singleton + Delegate |

### 3. データ層 (Models/)

SwiftData を使用したデータモデル。

| ファイル | 説明 |
|---------|------|
| `Schedule.swift` | 予定モデル |
| `Task.swift` | 課題モデル（ステータス管理） |
| `Alarm.swift` | アラームモデル |
| `Timetable.swift` | 時間割モデル |
| `UserSettings.swift` | ユーザー設定 |
| `GeoFence.swift` | ジオフェンスモデル |

## デザインパターン

### Singleton パターン

サービス層で使用。アプリ全体で状態を共有。

```swift
@Observable
final class MUSCATAuthManager {
    static let shared = MUSCATAuthManager()
    private init() {}
}
```

### Observable パターン

SwiftUI の `@Observable` マクロで状態変更を自動通知。

```swift
@Observable
final class LocationManager: NSObject {
    private(set) var authorizationStatus: CLAuthorizationStatus = .notDetermined
    // UI が自動的に更新される
}
```

### Delegate パターン

CoreLocation の位置情報コールバックで使用。

```swift
extension LocationManager: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didEnterRegion region: CLRegion) {
        // ジオフェンスに入った時の処理
    }
}
```

## データフロー

### 1. 課題の作成

```
User Input
    │
    ▼
TaskListView (SwiftUI)
    │
    ▼
@Environment(\.modelContext) modelContext
    │
    ▼
modelContext.insert(Task(...))
    │
    ▼
SwiftData (自動保存)
    │
    ▼
@Query tasks: [Task] (自動更新)
    │
    ▼
UI 更新
```

### 2. ジオフェンス通知

```
CLLocationManager (iOS)
    │
    ▼ didEnterRegion
LocationManager (Delegate)
    │
    ▼
sendNotification(for: geoFence)
    │
    ▼
UNUserNotificationCenter
    │
    ▼
ローカル通知表示
```

## 依存関係

### 外部フレームワーク

| フレームワーク | 用途 |
|--------------|------|
| SwiftUI | UI構築 |
| SwiftData | データ永続化 |
| CoreLocation | 位置情報・ジオフェンス |
| UserNotifications | ローカル通知 |
| MapKit | 地図表示（設定画面） |

### 依存関係図

```
SmartPlannerApp
    ├── GoogleAuthManager (環境オブジェクト)
    ├── MUSCATAuthManager (環境オブジェクト)
    ├── LocationManager (環境オブジェクト)
    └── ModelContainer (SwiftData)
            ├── Schedule
            ├── Task
            ├── Alarm
            ├── TimetableEntry
            ├── PeriodTime
            ├── UserSettings
            └── GeoFence
```

## セキュリティ

### デモモードの設計

本番APIとの接続はなく、ローカルデータのみ使用。

```swift
// MUSCATAuthManager.swift
func signIn(username: String, password: String) -> Bool {
    // 実際の認証は行わない（デモ）
    self.isSignedIn = true
    self.username = username
    // サンプルデータを生成
    createSampleAssignments()
    return true
}
```

### 位置情報の取り扱い

- 位置情報は端末内のみで処理
- 外部サーバーへの送信なし
- ジオフェンス監視はiOSが管理

## テスト戦略

### 推奨テスト構成

```
SmartPlannerTests/
├── Models/
│   ├── TaskTests.swift
│   ├── UserSettingsTests.swift
│   └── GeoFenceTests.swift
├── Services/
│   ├── AlarmCalculationServiceTests.swift
│   └── TimetableAlarmServiceTests.swift
└── Views/
    └── （UIテストは別プロジェクト）
```

## パフォーマンス最適化

### SwiftData クエリ

```swift
// 効率的なクエリ
@Query(filter: #Predicate<Task> { !$0.isCompleted },
       sort: \Task.dueDate)
private var pendingTasks: [Task]
```

### 遅延読み込み

```swift
// 大きなリストは LazyVStack を使用
LazyVStack {
    ForEach(tasks) { task in
        TaskRowView(task: task)
    }
}
```
