import SwiftUI
import Combine

// アプリ状態（サーバー正本のクライアント表現のモック）
// ローカル状態は表示最適化であり、実装では認可・期限・公開状態の正本にしない（技術仕様 §7.3）

@MainActor
final class AppState: ObservableObject {

    // MARK: 認証（AUTH-001〜003）
    @Published var nickname: String? = nil
    var isLoggedIn: Bool { nickname != nil }

    @Published var loginPrompt: LoginPrompt? = nil
    @Published var authCover: AuthCover? = nil
    /// §6.3 PendingIntent: 認証完了後に元の操作を1回だけ再実行する
    private var pendingIntent: (label: String, action: () -> Void)? = nil

    // MARK: データ
    @Published var bookmarks: [Bookmark] = []
    @Published var likedPostIDs: Set<String> = []
    @Published var outings: [Outing] = []
    @Published var myPosts: [MyPost] = []

    // MARK: ナビゲーション・シート
    @Published var selectedTab: AppTab = .home
    @Published var mapContext: MapContext = .initial
    @Published var saveDone: SaveDoneInfo? = nil
    @Published var outingCreation: OutingCreationSeed? = nil
    @Published var publishSeed: PublishSeed? = nil
    @Published var lastSearchQuery: String = ""

    // MARK: トースト
    @Published var toastText: String? = nil
    private var toastTask: Task<Void, Never>? = nil

    func toast(_ text: String) {
        toastText = text
        toastTask?.cancel()
        toastTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 2_400_000_000)
            if !Task.isCancelled { self?.toastText = nil }
        }
    }

    // MARK: - 参照ヘルパー

    func spot(_ id: String) -> Spot {
        MockData.spots.first(where: { $0.id == id }) ?? MockData.spots[0]
    }
    func outing(_ id: String) -> Outing? {
        outings.first(where: { $0.id == id })
    }
    func updateOuting(_ id: String, _ mutate: (inout Outing) -> Void) {
        guard let idx = outings.firstIndex(where: { $0.id == id }) else { return }
        mutate(&outings[idx])
    }
    func isSaved(_ spotID: String) -> Bool {
        bookmarks.contains(where: { $0.spotID == spotID })
    }
    /// 投稿別「その投稿をきっかけに保存された数」= 有効Bookmarkのみ集計（IMPACT-005）
    func attributedSaveCount(postID: String) -> Int {
        bookmarks.filter { $0.sourcePostID == postID }.count
    }
    func likeCount(_ post: PublicPost) -> Int {
        post.baseLikes + (likedPostIDs.contains(post.id) ? 1 : 0)
    }

    // MARK: - 認証フロー

    /// 書込操作の前に認証を要求。匿名なら意図を保持してログインを提示（AUTH-002 / §6.3）
    func requireAuth(_ label: String, action: @escaping () -> Void) {
        if isLoggedIn { action(); return }
        pendingIntent = (label, action)
        loginPrompt = LoginPrompt(label: label)
    }

    func mockSignInWithApple() {
        loginPrompt = nil
        // シート閉鎖アニメーションと fullScreenCover 提示の競合を避ける
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 450_000_000)
            self.authCover = .consent
        }
    }

    func agreeConsent() {
        authCover = .nickname
    }

    func finishAuth(nickname name: String) {
        nickname = name
        outings = MockData.seedOutings()
        authCover = nil
        let intent = pendingIntent
        pendingIntent = nil
        if let intent {
            toast("ようこそ、\(name)さん。中断していた操作を再開します")
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 500_000_000)
                intent.action()
            }
        } else {
            toast("ようこそ、\(name)さん")
        }
    }

    func cancelAuth() {
        pendingIntent = nil
        loginPrompt = nil
        authCover = nil
    }

    // MARK: - 保存（ATTR-001〜003 / SAVE-001〜006）

    /// sourcePostID: 投稿カード・投稿詳細からの保存時のみ渡す。スポット詳細・マップからは nil
    func toggleSave(spotID: String, sourcePostID: String?) {
        requireAuth("スポットの保存") { [weak self] in
            guard let self else { return }
            if let idx = self.bookmarks.firstIndex(where: { $0.spotID == spotID }) {
                // 解除: 無効化し、旧sourcePostの集計から除外（ATTR-003 / SAVE-004）
                self.bookmarks.remove(at: idx)
                self.toast("保存を解除しました")
            } else {
                // 再保存はその時点の導線で新しい帰属を決める（ATTR-003 / SAVE-005）
                self.bookmarks.insert(Bookmark(spotID: spotID, sourcePostID: sourcePostID, createdAt: Date()), at: 0)
                self.saveDone = SaveDoneInfo(spotID: spotID, sourcePostID: sourcePostID)
            }
        }
    }

    func toggleLike(postID: String) {
        requireAuth("いいね") { [weak self] in
            guard let self else { return }
            if self.likedPostIDs.contains(postID) {
                self.likedPostIDs.remove(postID)
            } else {
                self.likedPostIDs.insert(postID)
            }
        }
    }

    // MARK: - マップ（§6.2 MapContext）

    func openMap(_ context: MapContext) {
        mapContext = context
        selectedTab = .map
    }

    // MARK: - お出かけ（OUT-001〜004 / §7.4）

    func startOutingCreation(spotID: String?) {
        requireAuth("お出かけの作成") { [weak self] in
            guard let self else { return }
            let target = spotID ?? self.bookmarks.first?.spotID
            guard let target else {
                self.toast("まずは行きたいスポットを保存しましょう")
                self.selectedTab = .home
                return
            }
            self.outingCreation = OutingCreationSeed(spotID: target)
        }
    }

    /// Outing + OWNERメンバー + 最初の候補(SELECTED)を同時作成（OUT-002 / 技術仕様12.2）
    func createOuting(spotID: String, title: String, dateLabel: String?, memo: String?) {
        let outing = Outing(
            id: UUID().uuidString, title: title, state: .planning,
            members: [OutingMember(name: "あなた", isOwner: true)],
            dateLabel: dateLabel, memo: memo,
            candidates: [SpotCandidate(id: UUID().uuidString, spotID: spotID, addedBy: "あなた",
                                       otherVotes: 0, myVote: false, isSelected: true)],
            dateCandidates: [], photos: [])
        outings.insert(outing, at: 0)
        outingCreation = nil
        selectedTab = .outing
        toast("お出かけを作成しました（あなたがOWNERです）")
    }

    // MARK: - 公開投稿（POST-001〜006）

    func startPublish(seed: PublishSeed) {
        requireAuth("公開投稿の作成") { [weak self] in
            // ダイアログ・シート閉鎖直後の提示競合を避ける
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 350_000_000)
                self?.publishSeed = seed
            }
        }
    }

    func submitPost(spotID: String, photos: [String], caption: String) {
        let post = MyPost(id: UUID().uuidString, spotID: spotID, photos: photos,
                          caption: caption, status: .pendingModeration)
        myPosts.insert(post, at: 0)
        publishSeed = nil
        selectedTab = .me
        toast("投稿を受け付けました。確認中です")
        // デモ: 数秒後に安全判定を通過して公開（実装ではサーバー側モデレーション）
        let postID = post.id
        Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 6_000_000_000)
            guard let self else { return }
            if let idx = self.myPosts.firstIndex(where: { $0.id == postID }),
               self.myPosts[idx].status == .pendingModeration {
                self.myPosts[idx].status = .published
                self.toast("投稿が公開されました 🎉")
            }
        }
    }

    /// 投稿削除: 当該投稿をsourcePostIDとする保存の帰属を無効化（POST-006）
    /// Bookmark自体は維持し帰属だけ外す（技術仕様 OPEN-009 の推奨案）
    func deleteMyPost(_ postID: String) {
        myPosts.removeAll { $0.id == postID }
        bookmarks = bookmarks.map { b in
            guard b.sourcePostID == postID else { return b }
            return Bookmark(spotID: b.spotID, sourcePostID: nil, createdAt: b.createdAt)
        }
        toast("削除を受け付けました（帰属集計も再計算されます）")
    }

    // MARK: - アカウント削除（DEL-001）

    func deleteAccount() {
        nickname = nil
        bookmarks = []
        likedPostIDs = []
        myPosts = []
        outings = []
        selectedTab = .home
        mapContext = .initial
        toast("アカウント削除を受け付けました（30日以内にデータを削除します）")
    }
}
