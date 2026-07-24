import Foundation

// 初期地域: 東京都23区（要件 §0.3）。座標は近似値。
// 写真は権利確認済み素材（50スポット・100投稿）の代替プレースホルダー。

enum MockData {

    static let categories = ["グルメ・カフェ", "景色・自然", "文化・歴史", "買い物", "体験・レジャー", "その他"]
    static let areas = ["台東区", "世田谷区", "江東区", "渋谷区", "目黒区", "新宿区", "港区"]

    static let spots: [Spot] = [
        Spot(id: "s01", name: "豊洲ぐるり公園 夕景デッキ", area: "江東区", category: "景色・自然", emoji: "🌇",
             palette: [0xF7B267, 0xE86A33], latitude: 35.6497, longitude: 139.7745,
             hours: "終日開放", price: "無料", station: "市場前駅 徒歩7分",
             desc: "レインボーブリッジと夕日を一望できる海沿いデッキ。夕方の散歩コースに人気。"),
        Spot(id: "s02", name: "谷中銀座 夕やけだんだん", area: "台東区", category: "文化・歴史", emoji: "🏮",
             palette: [0xE8985E, 0xB4533A], latitude: 35.7278, longitude: 139.7669,
             hours: "店舗による", price: "無料", station: "日暮里駅 徒歩5分",
             desc: "昭和の面影が残る商店街。階段上からの夕焼けと食べ歩きが名物。"),
        Spot(id: "s03", name: "代々木公園 ピクニックエリア", area: "渋谷区", category: "景色・自然", emoji: "🌳",
             palette: [0x8FCB81, 0x3E8E4E], latitude: 35.6712, longitude: 139.6949,
             hours: "終日開放", price: "無料", station: "原宿駅 徒歩3分",
             desc: "芝生が広がる都心のオアシス。レジャーシートを広げてのんびり過ごせる。"),
        Spot(id: "s04", name: "蔵前 リバーサイドカフェ", area: "台東区", category: "グルメ・カフェ", emoji: "☕️",
             palette: [0xC9A227, 0x8C6A1D], latitude: 35.7038, longitude: 139.7906,
             hours: "9:00–19:00", price: "〜¥1,500", station: "蔵前駅 徒歩4分",
             desc: "隅田川を眺めながら自家焙煎コーヒーとプリンが楽しめる川沿いカフェ。"),
        Spot(id: "s05", name: "中目黒 桜並木テラス", area: "目黒区", category: "グルメ・カフェ", emoji: "🌸",
             palette: [0xF2A7C3, 0xC75B8B], latitude: 35.6440, longitude: 139.6982,
             hours: "11:00–21:00", price: "〜¥2,000", station: "中目黒駅 徒歩2分",
             desc: "目黒川沿いのテラス席。春は桜、夏は新緑のトンネルが目の前に広がる。"),
        Spot(id: "s06", name: "神楽坂 石畳の路地", area: "新宿区", category: "文化・歴史", emoji: "⛩️",
             palette: [0xA0A6B8, 0x5E6577], latitude: 35.7020, longitude: 139.7400,
             hours: "終日", price: "無料", station: "神楽坂駅 徒歩3分",
             desc: "黒塀と石畳が続く風情ある路地。夜は灯りがともり雰囲気が変わる。"),
        Spot(id: "s07", name: "下北沢 古着ストリート", area: "世田谷区", category: "買い物", emoji: "🧥",
             palette: [0x9AB8D8, 0x4A6FA5], latitude: 35.6613, longitude: 139.6681,
             hours: "12:00–20:00", price: "—", station: "下北沢駅 徒歩1分",
             desc: "個性派古着店が連なるエリア。掘り出し物探しに半日は欲しい。"),
        Spot(id: "s08", name: "清澄白河 ロースタリー", area: "江東区", category: "グルメ・カフェ", emoji: "🫘",
             palette: [0xB08968, 0x6F4E37], latitude: 35.6826, longitude: 139.7998,
             hours: "8:00–18:00", price: "〜¥1,200", station: "清澄白河駅 徒歩6分",
             desc: "倉庫を改装した焙煎所併設カフェ。豆の香りに包まれる空間。"),
        Spot(id: "s09", name: "等々力渓谷 遊歩道", area: "世田谷区", category: "景色・自然", emoji: "🍃",
             palette: [0x7FBF9E, 0x2E7D5B], latitude: 35.6021, longitude: 139.6486,
             hours: "終日開放", price: "無料", station: "等々力駅 徒歩3分",
             desc: "23区内とは思えない渓谷美。木漏れ日の遊歩道で森林浴ができる。"),
        Spot(id: "s10", name: "隅田川テラス 浅草側", area: "台東区", category: "景色・自然", emoji: "🌉",
             palette: [0x8EC5E8, 0x3D7AB5], latitude: 35.7106, longitude: 139.8005,
             hours: "終日開放", price: "無料", station: "浅草駅 徒歩3分",
             desc: "スカイツリーを対岸に望む川沿い遊歩道。朝も夜も気持ちいい散歩道。"),
        Spot(id: "s11", name: "表参道 デザインショップ巡り", area: "港区", category: "買い物", emoji: "🛍️",
             palette: [0xD8B4E2, 0x8E5BA6], latitude: 35.6653, longitude: 139.7123,
             hours: "11:00–20:00", price: "—", station: "表参道駅 徒歩2分",
             desc: "路地裏に点在するデザイン雑貨とギャラリーを巡るコース。"),
        Spot(id: "s12", name: "サンシャイン水族館", area: "豊島区", category: "体験・レジャー", emoji: "🐧",
             palette: [0x7FD1E8, 0x2A8FBD], latitude: 35.7290, longitude: 139.7191,
             hours: "10:00–18:00", price: "¥2,600", station: "池袋駅 徒歩10分",
             desc: "天空のペンギンが名物の都市型水族館。夜の営業日はデートにも。"),
        Spot(id: "s13", name: "月島 もんじゃストリート", area: "中央区", category: "グルメ・カフェ", emoji: "🍳",
             palette: [0xF2C879, 0xD08C2E], latitude: 35.6645, longitude: 139.7842,
             hours: "店舗による", price: "〜¥2,500", station: "月島駅 徒歩1分",
             desc: "80軒以上のもんじゃ焼き店が連なる名物ストリート。"),
        Spot(id: "s14", name: "二子玉川 河川敷", area: "世田谷区", category: "景色・自然", emoji: "🚲",
             palette: [0xA8D8A0, 0x5A9E62], latitude: 35.6110, longitude: 139.6280,
             hours: "終日開放", price: "無料", station: "二子玉川駅 徒歩5分",
             desc: "多摩川沿いの開放的な河川敷。サイクリングとピクニックの定番。")
    ]

    static let posts: [PublicPost] = [
        PublicPost(id: "p01", spotID: "s01", author: "yuki_stroll", month: "7月", baseLikes: 128,
                   caption: "日没30分前が最高でした。ベンチは早めに確保がおすすめ🌇"),
        PublicPost(id: "p02", spotID: "s05", author: "mio_trip", month: "4月", baseLikes: 342,
                   caption: "テラス席から桜が本当に目の前。開店直後なら並ばず入れました"),
        PublicPost(id: "p03", spotID: "s09", author: "hayato.k", month: "6月", baseLikes: 97,
                   caption: "駅から3分でこの緑。雨上がりは苔がきれいなので晴れた翌日が狙い目"),
        PublicPost(id: "p04", spotID: "s04", author: "運営編集部", month: "5月", baseLikes: 210,
                   caption: "川沿いの窓際席が特等席。名物プリンは午後には売り切れることも", isOfficial: true),
        PublicPost(id: "p05", spotID: "s02", author: "tabi_note", month: "7月", baseLikes: 156,
                   caption: "夕やけだんだんは17時台がベスト。メンチカツ食べ歩きも忘れずに"),
        PublicPost(id: "p06", spotID: "s12", author: "aoi_holiday", month: "6月", baseLikes: 188,
                   caption: "天空のペンギン、想像の3倍よかった。夕方は空いてます🐧"),
        PublicPost(id: "p07", spotID: "s10", author: "yuki_stroll", month: "7月", baseLikes: 74,
                   caption: "朝7時の隅田川テラス。人が少なくてスカイツリーを独り占め"),
        PublicPost(id: "p08", spotID: "s07", author: "ren_used", month: "5月", baseLikes: 63,
                   caption: "3時間で7店舗まわれた。掘り出し物は路地の奥にあり"),
        PublicPost(id: "p09", spotID: "s03", author: "mio_trip", month: "5月", baseLikes: 251,
                   caption: "日曜午前の代々木公園。木陰の芝生エリアが穴場です"),
        PublicPost(id: "p10", spotID: "s08", author: "coffee_log", month: "6月", baseLikes: 119,
                   caption: "焙煎の香りがすごい。ハンドドリップ講座も月1でやってるみたい"),
        PublicPost(id: "p11", spotID: "s06", author: "tabi_note", month: "6月", baseLikes: 88,
                   caption: "夜の神楽坂は別世界。石畳×提灯の灯りが最高に写真映えします"),
        PublicPost(id: "p12", spotID: "s13", author: "運営編集部", month: "7月", baseLikes: 143,
                   caption: "初めてなら明太子もちチーズが鉄板。土日は予約推奨です", isOfficial: true),
        PublicPost(id: "p13", spotID: "s14", author: "hayato.k", month: "7月", baseLikes: 52,
                   caption: "レンタサイクルで河川敷を30分。風が気持ちよすぎる"),
        PublicPost(id: "p14", spotID: "s11", author: "aoi_holiday", month: "6月", baseLikes: 95,
                   caption: "路地裏のギャラリーが無料でレベル高い。地図片手に巡るのが楽しい")
    ]

    /// ログイン後に投入するサンプルお出かけ（各状態のデモ用）
    static func seedOutings() -> [Outing] {
        [
            Outing(id: "o1", title: "谷中レトロさんぽ", state: .planning,
                   members: [OutingMember(name: "あなた", isOwner: true), OutingMember(name: "ゆき"), OutingMember(name: "れん")],
                   dateLabel: nil, memo: "食べ歩きメインでゆるく",
                   candidates: [
                       SpotCandidate(id: "c1", spotID: "s02", addedBy: "あなた", otherVotes: 2, myVote: false, isSelected: true),
                       SpotCandidate(id: "c2", spotID: "s10", addedBy: "ゆき", otherVotes: 1, myVote: false, isSelected: false),
                       SpotCandidate(id: "c3", spotID: "s04", addedBy: "れん", otherVotes: 0, myVote: false, isSelected: false)
                   ],
                   dateCandidates: [
                       DateCandidate(id: "d1", label: "8月2日(日)", otherVotes: 1, myVote: false),
                       DateCandidate(id: "d2", label: "8月9日(日)", otherVotes: 2, myVote: false)
                   ],
                   photos: []),
            Outing(id: "o2", title: "代々木ピクニック", state: .active,
                   members: [OutingMember(name: "あなた", isOwner: true), OutingMember(name: "みお")],
                   dateLabel: "7月20日(月・祝)", memo: nil,
                   candidates: [SpotCandidate(id: "c4", spotID: "s03", addedBy: "あなた", otherVotes: 0, myVote: false, isSelected: true)],
                   dateCandidates: [], photos: ["🌳", "🥯", "☀️", "🧃"]),
            Outing(id: "o3", title: "清澄白河カフェ巡り", state: .reviewing,
                   members: [OutingMember(name: "みお", isOwner: true), OutingMember(name: "あなた"), OutingMember(name: "はやと")],
                   dateLabel: "7月12日(日)", memo: nil,
                   candidates: [SpotCandidate(id: "c5", spotID: "s08", addedBy: "みお", otherVotes: 0, myVote: false, isSelected: true)],
                   dateCandidates: [], photos: ["☕️", "🍰", "📷", "🚶", "🫘", "🌿"], daysLeft: 7),
            Outing(id: "o4", title: "春の中目黒", state: .archived,
                   members: [OutingMember(name: "あなた", isOwner: true), OutingMember(name: "ゆき"), OutingMember(name: "みお"), OutingMember(name: "れん")],
                   dateLabel: "4月6日(日)", memo: nil,
                   candidates: [SpotCandidate(id: "c6", spotID: "s05", addedBy: "あなた", otherVotes: 0, myVote: false, isSelected: true)],
                   dateCandidates: [], photos: ["🌸", "🥂", "📸", "🌉", "💐", "🍡", "🎞️", "🌷"], isPaidArchive: true)
        ]
    }

    static let cameraRoll = ["🏞️", "🥪", "📸", "🌤️", "🧺", "🍧", "🚤", "🎪", "🌻"]
    static let extraPhotos = ["🏞️", "🍜", "🎡", "🌅", "🥤", "🛝", "⛲️", "🎠"]
    static let friendNames = ["はると", "さくら", "あおい", "そら"]
    static let extraDateLabels = ["8月11日(火・祝)", "8月16日(日)", "8月23日(日)", "8月30日(日)"]
}
