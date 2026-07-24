import SwiftUI
import CoreLocation

// MARK: - スポット（Spot / SpotSource は正規レコード。モックでは統合表現）

struct Spot: Identifiable, Hashable {
    let id: String
    let name: String
    let area: String
    let category: String
    let emoji: String
    let palette: [UInt32]        // グラデーション2色（権利確認済み写真の代替表現）
    let latitude: Double
    let longitude: Double
    let hours: String
    let price: String
    let station: String
    let desc: String

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    var colors: [Color] { palette.map { Color(hex: $0) } }
}

// MARK: - 公開投稿（運営・他ユーザー投入分）

struct PublicPost: Identifiable, Hashable {
    let id: String
    let spotID: String
    let author: String
    let month: String
    let baseLikes: Int
    let caption: String
    var isOfficial: Bool = false
}

// MARK: - 保存（Bookmark: ATTR-001〜003 / SAVE-001〜005）

struct Bookmark: Identifiable {
    let id = UUID()
    let spotID: String
    /// 投稿カード・投稿詳細からの保存時のみ設定。スポット詳細・マップからは nil（ATTR-002）
    let sourcePostID: String?
    let createdAt: Date
}

// MARK: - お出かけ（OUT / CAND / VOTE / DATE / STATE）

enum OutingState: String {
    case planning = "PLANNING"
    case active = "ACTIVE"
    case reviewing = "REVIEWING"
    case archived = "ARCHIVED"
    case canceled = "CANCELED"

    var label: String {
        switch self {
        case .planning: return "計画中"
        case .active: return "おでかけ中"
        case .reviewing: return "ふりかえり"
        case .archived: return "アーカイブ"
        case .canceled: return "中止"
        }
    }
    var tint: Color {
        switch self {
        case .planning: return Color(hex: 0x2563AC)
        case .active: return Color(hex: 0x22824A)
        case .reviewing: return Color(hex: 0xA8720F)
        case .archived: return Color(hex: 0x66707E)
        case .canceled: return Color(hex: 0xB03A3A)
        }
    }
    var background: Color {
        switch self {
        case .planning: return Color(hex: 0xE7F0FB)
        case .active: return Color(hex: 0xE5F6EC)
        case .reviewing: return Color(hex: 0xFCF1DE)
        case .archived: return Color(hex: 0xECEEF2)
        case .canceled: return Color(hex: 0xF6E4E4)
        }
    }
}

struct OutingMember: Identifiable, Hashable {
    let id = UUID()
    let name: String
    var isOwner: Bool = false
}

struct SpotCandidate: Identifiable {
    let id: String
    let spotID: String
    let addedBy: String
    var otherVotes: Int
    var myVote: Bool
    var isSelected: Bool

    var voteCount: Int { otherVotes + (myVote ? 1 : 0) }
}

struct DateCandidate: Identifiable {
    let id: String
    let label: String
    var otherVotes: Int
    var myVote: Bool

    var voteCount: Int { otherVotes + (myVote ? 1 : 0) }
}

struct Outing: Identifiable {
    let id: String
    var title: String
    var state: OutingState
    var members: [OutingMember]
    var dateLabel: String?
    var memo: String?
    var candidates: [SpotCandidate]
    var dateCandidates: [DateCandidate]
    var photos: [String]         // 非公開アルバム（絵文字プレースホルダー）
    var daysLeft: Int = 10       // REVIEWING の残り日数
    var isPaidArchive: Bool = false

    var selectedSpotID: String? { candidates.first(where: { $0.isSelected })?.spotID }
    var isOwnedByMe: Bool { members.first(where: { $0.isOwner })?.name == "あなた" }
}

// MARK: - 自分の公開投稿（POST-005 状態機械）

enum MyPostStatus: String {
    case pendingModeration = "PENDING_MODERATION"
    case published = "PUBLISHED"
    case rejected = "REJECTED"

    var label: String {
        switch self {
        case .pendingModeration: return "確認中"
        case .published: return "公開中"
        case .rejected: return "非承認"
        }
    }
    var tint: Color {
        switch self {
        case .pendingModeration: return Color(hex: 0xA8720F)
        case .published: return Color(hex: 0x22824A)
        case .rejected: return Color(hex: 0xB03A3A)
        }
    }
    var background: Color {
        switch self {
        case .pendingModeration: return Color(hex: 0xFCF1DE)
        case .published: return Color(hex: 0xE5F6EC)
        case .rejected: return Color(hex: 0xF6E4E4)
        }
    }
}

struct MyPost: Identifiable {
    let id: String
    let spotID: String
    let photos: [String]
    let caption: String
    var status: MyPostStatus
    var likes: Int = 0
}

// MARK: - MapContext（技術仕様 §6.2: 進入文脈を値として受け取る）

enum MapContext: Equatable {
    case initial                       // 初回: OS権限を出さず選択肢を提示（MAP-002）
    case nearbyCurrentLocation
    case area(String)
    case searchResults(query: String, spotIDs: [String])
    case bookmarks
    case aroundSpot(String)

    var label: String? {
        switch self {
        case .initial: return nil
        case .nearbyCurrentLocation: return "現在地周辺"
        case .area(let a): return a
        case .searchResults(let q, _): return "「\(q)」の結果"
        case .bookmarks: return "保存したスポット"
        case .aroundSpot: return "スポット周辺"
        }
    }
}

// MARK: - タブ（§11.1 5タブ固定）

enum AppTab: Hashable {
    case home, map, saved, outing, me
}

// MARK: - 認証フロー用（AUTH-001〜003 / §6.3 PendingIntent）

struct LoginPrompt: Identifiable {
    let id = UUID()
    let label: String
}

enum AuthCover: String, Identifiable {
    case consent, nickname
    var id: String { rawValue }
}

struct SaveDoneInfo: Identifiable {
    let id = UUID()
    let spotID: String
    let sourcePostID: String?
}

struct PublishSeed: Identifiable {
    let id = UUID()
    var photos: [String]
    var spotID: String?
}

struct OutingCreationSeed: Identifiable {
    let id = UUID()
    let spotID: String
}
