# スポット（仮称）SwiftUI モック v0.1

要件定義書 v1.2 / 技術仕様検討書 v0.2 に基づく、iPhone ネイティブ（Swift + SwiftUI）のインタラクティブUIモックです。
`mock/index.html`（HTML版モック）と同等の体験を SwiftUI で再現しています。

## 動かし方

**Xcode（Mac）で開く**

1. `ios/SpotMock.swiftpm` をダブルクリック（または Xcode で開く）
2. 実行先に iPhone シミュレータ（iOS 17 以降）を選択
3. ⌘R で実行

Swift Playgrounds App パッケージ形式（`.swiftpm`）なので、`.xcodeproj` の生成や依存ツールは不要です。iPad の Swift Playgrounds アプリでも開けます。

> `Package.swift` の `appIcon` / `accentColor` でエラーが出る場合は、その2引数を削除してください（プレースホルダー指定のため、環境によって使用可能な値が異なることがあります）。

## 構成（技術仕様 §7.2 のモジュール境界を1ターゲット内で模倣）

| ファイル | 役割 | 対応 |
|---|---|---|
| `App.swift` | エントリ、5タブ、共通シート、トースト | §11.1, AppShell |
| `DesignSystem.swift` | デザイントークン（色・spacing・radius）、共通部品 | §4, DesignFoundation |
| `Models.swift` | Spot / PublicPost / Bookmark / Outing / MapContext 等 | §14.1, Domain |
| `MockData.swift` | 東京23区14スポット・14投稿・サンプルお出かけ | §0.3 初期コンテンツの代替 |
| `AppState.swift` | 状態・保存帰属・認証・状態遷移のロジック | Domain / Data |
| `AuthViews.swift` | ログイン要求 → SIWA(モック) → 同意 → ニックネーム | AUTH-001〜003 |
| `HomeView.swift` | フィード、投稿詳細、公開プロフィール | DISC, LIKE, PROF |
| `SearchViews.swift` | 検索、カテゴリー、検索結果（一覧/地図切替） | SRCH-001〜003 |
| `SpotDetailView.swift` | スポット詳細、外部地図への行き方引き渡し | SPOT-004, MAP-005 |
| `MapTabView.swift` | MapKit 独立マップ、MapContext、SpotPeekCard | MAP-001〜005, §6.2 |
| `SavedView.swift` | 保存一覧（帰属表示つき） | SAVE-007〜009 |
| `OutingViews.swift` | お出かけ作成・候補投票・状態遷移・アルバム・有料保存 | OUT/CAND/VOTE/DATE/STATE/ARCH |
| `PublishViews.swift` | 公開投稿 3ステップ（選択→作成→公開前確認） | POST-001〜006 |
| `MeView.swift` | 自分、投稿別反応（いいね数・保存された数）、設定 | PROF-001, IMPACT-001〜004 |

## 再現している主要仕様

- **匿名閲覧 → 書込時認証**: 保存・いいね等で Sign in with Apple（モック）→ 18歳同意 → ニックネーム → **中断していた操作へ自動復帰**（PendingIntent, §6.3)
- **保存帰属**: 投稿カード/投稿詳細からの保存のみ `sourcePostID` を記録。スポット詳細・マップからは帰属なし。解除→再保存は新しい保存（ATTR-001〜003)
- **MapContext**: 現在地周辺/エリア/検索結果/保存/スポット周辺の文脈を引き継いで独立マップへ遷移。初回はOS権限を出さず選択肢を提示（MAP-002)
- **お出かけ**: 1人から作成、日程未定OK、候補「行きたい」/日程「行ける」投票、OWNERの明示操作で PLANNING→ACTIVE→REVIEWING（残り日数）→ARCHIVED
- **10日振り返り・有料保存**: 1人の購入で元参加メンバー全員が閲覧、ARCHIVEDは閲覧専用、未購入は期限後削除（ARCH-001〜007）
- **公開投稿**: 本人素材1〜3枚＋スポット必須＋公開前確認（権利・被写体チェック必須）→ 確認中 → 公開（デモでは6秒後に自動承認）
- **投稿削除**: 当該投稿を起点とする保存の帰属を無効化（Bookmark自体は維持 = OPEN-009 推奨案）

## P0で意図的に無いもの（Feature Gate OFF）

短尺動画・公開リスト・おでかけログ・簡易カメラ（成長フェーズ）、Push通知・通知タブ・フォロー・コメント・DM、アプリ内ターンバイターンナビ。

## モック上の割り切り

- 写真は権利確認済み素材の代替としてグラデーション＋絵文字のプレースホルダー
- サーバー処理（認可・モデレーション・期限ジョブ・課金検証）はローカル状態で代替。REVIEWING の「10日経過をシミュレート」など紫のカードはデモ専用操作
- 実データ連携・永続化なし（起動ごとに初期状態）
