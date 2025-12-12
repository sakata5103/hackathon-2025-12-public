# SmartPlanner

<p align="center">
  <img src="screenshots/app-icon.png" alt="SmartPlanner Icon" width="120">
</p>

<p align="center">
  <strong>予定管理 × 自動目覚ましアプリ</strong><br>
  大学生の生活を効率化する iOS アプリ
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Platform-iOS%2017%2B-blue" alt="Platform">
  <img src="https://img.shields.io/badge/Swift-5-orange" alt="Swift">
  <img src="https://img.shields.io/badge/SwiftUI-blue" alt="SwiftUI">
  <img src="https://img.shields.io/badge/License-MIT-green" alt="License">
</p>

---

## 概要

SmartPlanner は、予定・課題・時間割を一元管理し、時間割に合わせて自動でアラームを設定する iOS アプリです。大学生活をスマートにサポートします。

### 主な特徴

- **スケジュール管理**: カレンダーで予定を視覚的に管理
- **課題管理**: 3段階ステータス（未完了/進行中/完了）で進捗を把握
- **時間割設定**: 曜日×時限のグリッド形式で時間割を管理
- **自動アラーム**: 時間割から自動で起床アラームを設定
- **逆算アラーム**: 移動時間・身支度時間を考慮した起床時刻計算
- **乗り過ごし防止**: ジオフェンスで目的地接近時に通知

---

## スクリーンショット

<p align="center">
  <img src="screenshots/home.png" width="200" alt="ホーム画面">
  <img src="screenshots/schedule.png" width="200" alt="スケジュール">
  <img src="screenshots/tasks.png" width="200" alt="課題管理">
  <img src="screenshots/settings.png" width="200" alt="設定">
</p>

---

## 機能一覧

### 基本機能

| 機能 | 説明 |
|------|------|
| ホーム | 今日の予定・課題・次のアラームを一覧表示 |
| スケジュール | カレンダー形式での予定管理 |
| 課題管理 | 課題の追加・編集・ステータス管理 |
| アラーム | 手動・自動アラームの設定 |
| 時間割 | 曜日×時限のグリッド形式で管理 |

### 拡張機能

| 機能 | 説明 |
|------|------|
| MUSCAT連携 | 大学システムとの連携（デモモード） |
| Google Classroom | 課題の連携（デモモード） |
| 移動時間設定 | 大学までの移動時間を設定 |
| 身支度時間設定 | 起床から出発までの時間を設定 |
| ジオフェンス | 目的地接近時の通知設定 |

---

## 技術スタック

| カテゴリ | 技術 |
|----------|------|
| 言語 | Swift 5 |
| UI フレームワーク | SwiftUI |
| データベース | SwiftData |
| 位置情報 | CoreLocation |
| 通知 | UserNotifications |
| 最小対応 OS | iOS 17.0+ |
| 開発環境 | Xcode 15+ |

---

## セットアップ

### 必要条件

- macOS 14.0 (Sonoma) 以降
- Xcode 15.0 以降
- iOS 17.0 以降のデバイスまたはシミュレーター

### インストール手順

1. **リポジトリをクローン**

```bash
git clone https://github.com/yourusername/SmartPlanner-iOS.git
cd SmartPlanner-iOS
```

2. **Xcode でプロジェクトを開く**

```bash
open SmartPlanner/SmartPlanner.xcodeproj
```

3. **署名設定を変更**

   - Xcode > Signing & Capabilities
   - Team を自分のアカウントに変更
   - Bundle Identifier を一意の値に変更（例: `com.yourname.SmartPlanner`）

4. **ビルド & 実行**

   - `Cmd + R` でシミュレーターまたは実機で実行

---

## プロジェクト構成

```
SmartPlanner/
├── SmartPlanner.xcodeproj     # Xcode プロジェクト
└── SmartPlanner/
    ├── SmartPlannerApp.swift  # アプリエントリーポイント
    ├── Models/                # データモデル
    │   ├── Schedule.swift     # 予定
    │   ├── Task.swift         # 課題（ステータス管理対応）
    │   ├── Alarm.swift        # アラーム
    │   ├── Timetable.swift    # 時間割
    │   ├── UserSettings.swift # ユーザー設定
    │   └── GeoFence.swift     # ジオフェンス
    ├── Views/                 # 画面
    │   ├── MainTabView.swift         # タブバー
    │   ├── HomeView.swift            # ホーム画面
    │   ├── ScheduleView.swift        # スケジュール画面
    │   ├── TaskListView.swift        # 課題一覧
    │   ├── AlarmListView.swift       # アラーム一覧
    │   ├── TimetableView.swift       # 時間割設定
    │   ├── SettingsView.swift        # 設定画面
    │   └── GeoFenceSettingsView.swift # ジオフェンス設定
    ├── Services/              # サービス層
    │   ├── GoogleAuthManager.swift       # Google連携
    │   ├── MUSCATAuthManager.swift       # MUSCAT連携
    │   ├── TimetableAlarmService.swift   # 時間割アラーム
    │   ├── AlarmCalculationService.swift # アラーム計算
    │   └── LocationManager.swift         # 位置情報管理
    └── Assets.xcassets/       # アセット
```

---

## 使い方

### 時間割の設定

1. 設定タブ > 時間割設定 を開く
2. 曜日と時限をタップして科目を追加
3. 科目名、教師名、教室を入力
4. 色を選択して保存

### 課題の管理

1. 課題タブで「＋」ボタンをタップ
2. 課題名、締切、優先度を入力
3. ステータスアイコンをタップしてステータスを変更
   - ⭕ 未完了
   - 🔵 進行中
   - ✅ 完了

### ジオフェンスの設定

1. 設定タブ > 乗り過ごし防止 を開く
2. プリセット（大学キャンパス）を追加、またはカスタム場所を登録
3. 位置情報の権限を「常に許可」に設定

---

## データモデル

### Task（課題）

```swift
@Model
final class Task {
    var id: UUID
    var title: String
    var taskDescription: String
    var dueDate: Date
    var status: TaskStatus      // 未完了/進行中/完了
    var priority: TaskPriority  // 低/中/高
    var courseName: String
    var sourceType: TaskSourceType  // 手動/Classroom/MUSCAT
}
```

### UserSettings（ユーザー設定）

```swift
@Model
final class UserSettings {
    var travelMinutes: Int = 30      // 移動時間（分）
    var preparationMinutes: Int = 30 // 身支度時間（分）
}
```

### GeoFence（ジオフェンス）

```swift
@Model
final class GeoFence {
    var name: String
    var latitude: Double
    var longitude: Double
    var radiusMeters: Double = 500
    var isEnabled: Bool = true
}
```

---

## ライセンス

このプロジェクトは MIT ライセンスの下で公開されています。詳細は [LICENSE](LICENSE) を参照してください。

---

## 作者

**ことるき**

---

## 貢献

バグ報告や機能リクエストは [Issues](https://github.com/yourusername/SmartPlanner-iOS/issues) からお願いします。

プルリクエストも歓迎します！

---

## 謝辞

- SwiftUI / SwiftData を使用
- CoreLocation でジオフェンス機能を実装
