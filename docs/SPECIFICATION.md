# SmartPlanner 仕様書 v2.0

## 1. アプリ概要

### 1.1 アプリ名
**SmartPlanner** - 予定管理 × 自動目覚ましアプリ

### 1.2 コンセプト
大学生の生活を効率化するため、予定・課題・時間割を一元管理し、移動時間を考慮した自動アラームと乗り過ごし防止機能を提供する。

### 1.3 ターゲットユーザー
- 大学生（特に武蔵野大学の学生）
- 複数の授業・課題を管理する必要がある学生
- 電車やバスでの通学者

### 1.4 対応環境

| 項目 | 要件 |
|------|------|
| OS | iOS 17.0+ |
| 開発言語 | Swift 5 |
| UI フレームワーク | SwiftUI |
| データベース | SwiftData |
| 開発環境 | Xcode 15+ |

---

## 2. 画面構成

### 2.1 タブ構成

| タブ | アイコン | 機能 |
|------|---------|------|
| ホーム | house | 今日の予定・課題・アラームを一覧表示 |
| スケジュール | calendar | カレンダー形式での予定管理 |
| 課題 | checklist | 課題のステータス管理 |
| アラーム | alarm | アラームの設定・管理 |
| 設定 | gear | 各種設定・連携 |

### 2.2 設定画面の構成

```
設定
├── アカウント連携
│   ├── Google Classroom（デモ）
│   └── MUSCAT（デモ）
├── 時間割
│   └── 時間割設定
├── アラーム設定
│   └── 移動・身支度時間
├── 乗り過ごし防止
│   └── ジオフェンス設定
├── 通知設定
│   ├── デフォルト通知時間
│   └── 通知の詳細設定
└── アプリ情報
    ├── バージョン
    └── このアプリについて
```

---

## 3. データモデル

### 3.1 Task（課題）

| フィールド | 型 | 説明 |
|-----------|-----|------|
| id | UUID | 一意識別子 |
| title | String | 課題名 |
| taskDescription | String | 説明 |
| dueDate | Date | 締切日時 |
| estimatedMinutes | Int | 推定所要時間（分） |
| priority | TaskPriority | 優先度（低/中/高） |
| status | TaskStatus | ステータス（未完了/進行中/完了） |
| isCompleted | Bool | 完了フラグ（後方互換性） |
| completedAt | Date? | 完了日時 |
| courseName | String | 科目名 |
| sourceType | TaskSourceType | ソース（手動/Classroom/MUSCAT） |
| externalId | String? | 外部システムのID |
| createdAt | Date | 作成日時 |
| updatedAt | Date | 更新日時 |

#### TaskStatus（課題ステータス）

| 値 | 表示名 | アイコン | 色 |
|----|--------|---------|-----|
| pending | 未完了 | circle | gray |
| inProgress | 進行中 | circle.lefthalf.filled | blue |
| completed | 完了 | checkmark.circle.fill | green |

### 3.2 UserSettings（ユーザー設定）

| フィールド | 型 | デフォルト | 説明 |
|-----------|-----|----------|------|
| id | UUID | - | 一意識別子 |
| travelMinutes | Int | 30 | 移動時間（分） |
| preparationMinutes | Int | 30 | 身支度時間（分） |
| createdAt | Date | - | 作成日時 |
| updatedAt | Date | - | 更新日時 |

**計算プロパティ:**
- `totalPreparationMinutes`: 移動時間 + 身支度時間
- `calculateWakeUpTime(for:)`: 予定時刻から起床時刻を逆算

### 3.3 GeoFence（ジオフェンス）

| フィールド | 型 | デフォルト | 説明 |
|-----------|-----|----------|------|
| id | UUID | - | 一意識別子 |
| name | String | - | 場所名 |
| latitude | Double | - | 緯度 |
| longitude | Double | - | 経度 |
| radiusMeters | Double | 500 | 通知範囲（メートル） |
| isEnabled | Bool | true | 有効/無効 |
| notifyOnApproach | Bool | true | 接近時に通知 |
| notificationMessage | String | - | 通知メッセージ |
| createdAt | Date | - | 作成日時 |
| updatedAt | Date | - | 更新日時 |

**プリセット:**
- 武蔵野大学 有明キャンパス (35.6329, 139.7897)
- 武蔵野大学 武蔵野キャンパス (35.7235, 139.5589)

---

## 4. 機能仕様

### 4.1 課題ステータス管理

#### 4.1.1 概要
課題を「未完了」「進行中」「完了」の3段階で管理する。

#### 4.1.2 操作方法
1. 課題一覧画面でステータスアイコンをタップ
2. メニューから新しいステータスを選択
3. ステータスが即座に更新される

#### 4.1.3 フィルター機能
- 「すべて」: 全ての課題を表示
- 「未完了」: 未完了の課題のみ
- 「進行中」: 進行中の課題のみ
- 「完了」: 完了した課題のみ

### 4.2 MUSCAT連携

#### 4.2.1 概要
大学のMUSCATシステムと連携して課題を取得する（デモモード）。

#### 4.2.2 ログイン手順
1. 設定 > MUSCAT を開く
2. 学籍番号とパスワードを入力
3. 「ログイン（デモ）」をタップ
4. デモアカウントとして認証される

#### 4.2.3 デモモードの動作
- 任意のID/パスワードでログイン成功
- サンプル課題が自動追加される
- 課題のステータス管理に対応

### 4.3 移動・身支度時間設定

#### 4.3.1 概要
予定開始時刻から逆算して適切な起床時刻を計算する。

#### 4.3.2 計算式
```
起床時刻 = 予定開始時刻 - 移動時間 - 身支度時間
```

#### 4.3.3 設定項目

| 項目 | 範囲 | 刻み | デフォルト |
|------|------|------|----------|
| 移動時間 | 5〜180分 | 5分 | 30分 |
| 身支度時間 | 5〜120分 | 5分 | 30分 |

#### 4.3.4 表示例
```
移動時間: 45分
身支度時間: 30分
合計準備時間: 75分

例: 9:00開始の授業の場合
→ 7:45に起床
```

### 4.4 ジオフェンス（乗り過ごし防止）

#### 4.4.1 概要
目的地に近づくと通知で知らせ、電車やバスでの乗り過ごしを防止する。

#### 4.4.2 必要な権限
- **位置情報**: 「常に許可」が必要
- **通知**: 許可が必要

#### 4.4.3 設定項目

| 項目 | 説明 |
|------|------|
| 場所名 | 通知に表示される名前 |
| 緯度 | 目的地の緯度 |
| 経度 | 目的地の経度 |
| 通知範囲 | 100m〜1000m（100m刻み） |
| 通知メッセージ | カスタムメッセージ |

#### 4.4.4 プリセット

| 名前 | 緯度 | 経度 | 通知範囲 |
|------|------|------|---------
| 武蔵野大学 有明キャンパス | 35.6329 | 139.7897 | 500m |
| 武蔵野大学 武蔵野キャンパス | 35.7235 | 139.5589 | 500m |

#### 4.4.5 動作フロー
1. ジオフェンスを登録・有効化
2. 位置情報の監視を開始
3. 指定範囲に入ると通知を送信
4. 「まもなく到着します」などのメッセージを表示

---

## 5. サービス層

### 5.1 MUSCATAuthManager

| メソッド | 説明 |
|---------|------|
| `signIn(username:password:)` | ログイン |
| `signOut()` | ログアウト |
| `addAssignment(_:)` | 課題追加 |
| `updateAssignment(_:)` | 課題更新 |
| `deleteAssignment(_:)` | 課題削除 |

### 5.2 AlarmCalculationService

| メソッド | 説明 |
|---------|------|
| `calculateWakeUpTime(eventTime:travelMinutes:preparationMinutes:)` | 起床時刻を計算 |
| `calculateTimeline(eventTime:travelMinutes:preparationMinutes:)` | タイムライン全体を計算 |

### 5.3 LocationManager

| メソッド | 説明 |
|---------|------|
| `requestWhenInUseAuthorization()` | 使用中のみの権限リクエスト |
| `requestAlwaysAuthorization()` | 常に許可の権限リクエスト |
| `startMonitoring(geoFence:)` | ジオフェンス監視開始 |
| `stopMonitoring(geoFence:)` | ジオフェンス監視停止 |
| `stopAllMonitoring()` | 全監視停止 |

---

## 6. 画面遷移

### 6.1 設定画面からの遷移

```
設定 (SettingsView)
│
├─→ Google Classroom (GoogleConnectionView)
│   ├─→ 課題追加 (AddAssignmentView)
│   └─→ 課題編集 (EditAssignmentView)
│
├─→ MUSCAT (MUSCATConnectionView)
│
├─→ 時間割設定 (TimetableSettingsView)
│   └─→ 時間割編集 (TimetableView)
│
├─→ 移動・身支度時間 (AlarmSettingsView)
│
├─→ ジオフェンス設定 (GeoFenceSettingsView)
│   └─→ ジオフェンス追加 (AddGeoFenceView)
│
├─→ 通知の詳細設定 (NotificationSettingsView)
│
└─→ このアプリについて (AboutView)
```

---

## 7. 技術的な制約

### 7.1 iOSの制約

| 制約 | 内容 |
|------|------|
| ローカル通知 | 最大64個まで予約可能 |
| ジオフェンス | 最大20個まで登録可能 |
| バックグラウンド実行 | 位置情報は「常に許可」が必要 |

### 7.2 デモモードの制限
- Google Classroom: 実際のAPIには接続しない
- MUSCAT: 実際のスクレイピングは行わない
- 課題データはUserDefaultsに保存

---

## 8. 今後の拡張予定

1. **実際のMUSCAT連携**: Seleniumによるスクレイピング
2. **Google Classroom OAuth**: 本番APIとの連携
3. **ルート検索**: Google Directions APIによる移動時間自動取得
4. **AI課題分析**: 課題内容から所要時間を自動推定
5. **ウィジェット**: ホーム画面ウィジェットでの表示

---

## 9. 変更履歴

| バージョン | 日付 | 変更内容 |
|-----------|------|---------|
| 1.0.0 | 2025/12/10 | 初回リリース |
| 2.0.0 | 2025/12/13 | MUSCAT連携、移動時間設定、ジオフェンス、課題ステータス管理を追加 |
