import SwiftUI

// MARK: - 自分タブ（PROF-001 / IMPACT-001〜004）

struct MeView: View {
    @EnvironmentObject var app: AppState
    @State private var showSettings = false

    var body: some View {
        Group {
            if !app.isLoggedIn {
                ScrollView {
                    StateCanvasView(
                        art: "👤",
                        title: "ログインして始めよう",
                        message: "保存・お出かけ・投稿にはログインが必要です。\n閲覧はこのままでも続けられます。",
                        actionTitle: " Appleでサインイン"
                    ) {
                        app.requireAuth("ログイン") {}
                    }
                    .padding(.top, 60)
                }
            } else {
                profileBody
            }
        }
        .background(DS.canvas)
        .navigationTitle("自分")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if app.isLoggedIn {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Label("設定", systemImage: "gearshape")
                    }
                }
            }
        }
        .sheet(isPresented: $showSettings) {
            SettingsSheet()
                .presentationDetents([.medium])
        }
    }

    private var profileBody: some View {
        let publishedCount = app.myPosts.filter { $0.status == .published }.count
        let totalLikes = app.myPosts.reduce(0) { $0 + $1.likes }
        let totalSaves = app.myPosts.reduce(0) { $0 + app.attributedSaveCount(postID: $1.id) }

        return ScrollView {
            VStack(alignment: .leading, spacing: DS.sp4) {
                HStack(spacing: DS.sp3) {
                    Circle()
                        .fill(LinearGradient(colors: [Color(hex: 0x7FD1C5), DS.accent],
                                             startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 64, height: 64)
                        .overlay(Text("🌿").font(.title2))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("@\(app.nickname ?? "")").font(.title3.weight(.bold))
                        Text("東京を中心にお出かけ中")
                            .font(.caption)
                            .foregroundStyle(DS.textSecondary)
                    }
                }

                // 反応は集計のみ。反応者は特定させない（IMPACT-003）
                HStack(spacing: DS.sp3) {
                    statBox("\(publishedCount)", "公開投稿")
                    statBox("\(totalLikes)", "共感された")
                    statBox("\(totalSaves)", "行きたい場所として\n保存された")
                }

                Text("反応は集計だけをお知らせします。誰が反応したかは表示されません。反応がなくても投稿はあなたの旅の記録として残ります。")
                    .font(.caption2)
                    .foregroundStyle(DS.textSecondary)
                    .lineSpacing(3)

                Button {
                    app.startPublish(seed: PublishSeed(photos: [], spotID: nil))
                } label: {
                    Label("スポットを投稿する", systemImage: "megaphone.fill")
                        .font(.body.weight(.bold))
                        .frame(maxWidth: .infinity, minHeight: 40)
                }
                .buttonStyle(.borderedProminent)

                SectionTitle(text: "自分の投稿")
                if app.myPosts.isEmpty {
                    StateCanvasView(
                        art: "📣",
                        title: "まだ投稿がありません",
                        message: "カメラロールやお出かけの写真から、\nおすすめスポットを共有できます")
                } else {
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: DS.sp3), GridItem(.flexible())], spacing: DS.sp3) {
                        ForEach(app.myPosts) { post in
                            let spot = app.spot(post.spotID)
                            NavigationLink {
                                MyPostDetailView(postID: post.id)
                            } label: {
                                VStack(alignment: .leading, spacing: 5) {
                                    PhotoPlaceholder(colors: spot.colors, emoji: post.photos.first ?? "📷", emojiSize: 40)
                                        .aspectRatio(1, contentMode: .fit)
                                        .clipShape(RoundedRectangle(cornerRadius: DS.rCard, style: .continuous))
                                    Text(spot.name)
                                        .font(.caption.weight(.bold))
                                        .foregroundStyle(DS.textPrimary)
                                        .lineLimit(1)
                                    StatusBadge(text: post.status.label,
                                                tint: post.status.tint,
                                                background: post.status.background)
                                }
                            }
                        }
                    }
                }

                SectionTitle(text: "思い出")
                Text("過去のお出かけのアルバムは「お出かけ」タブから見られます。端末内の写真はいつでも無料で見返せます。")
                    .font(.caption)
                    .foregroundStyle(DS.textSecondary)
                    .lineSpacing(3)
            }
            .padding(DS.sp4)
        }
    }

    private func statBox(_ number: String, _ label: String) -> some View {
        VStack(spacing: 3) {
            Text(number).font(.title2.weight(.black))
            Text(label)
                .font(.caption2)
                .foregroundStyle(DS.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, DS.sp3)
        .background(DS.surface, in: RoundedRectangle(cornerRadius: DS.rCard, style: .continuous))
        .shadow(color: .black.opacity(0.05), radius: 6, y: 2)
    }
}

// MARK: - 自分の投稿詳細（IMPACT-002 / POST-006）

struct MyPostDetailView: View {
    @EnvironmentObject var app: AppState
    @Environment(\.dismiss) private var dismiss
    let postID: String
    @State private var showDeleteConfirm = false

    var body: some View {
        Group {
            if let post = app.myPosts.first(where: { $0.id == postID }) {
                content(post)
            } else {
                StateCanvasView(art: "🗑", title: "削除済みの投稿です", message: "この投稿は削除されました")
            }
        }
        .background(DS.canvas)
        .navigationTitle("自分の投稿")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func content(_ post: MyPost) -> some View {
        let spot = app.spot(post.spotID)
        let saves = app.attributedSaveCount(postID: post.id)
        let statusText: String = {
            switch post.status {
            case .pendingModeration: return "確認中：安全確認を通過すると公開されます"
            case .published: return "公開中"
            case .rejected: return "非承認：ガイドラインをご確認のうえ再作成できます"
            }
        }()

        return ScrollView {
            VStack(alignment: .leading, spacing: DS.sp4) {
                PhotoPlaceholder(colors: spot.colors, emoji: post.photos.first ?? "📷", emojiSize: 64, showScrim: true)
                    .aspectRatio(4.0/5.0, contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: DS.rMedia, style: .continuous))

                HStack(spacing: DS.sp2) {
                    StatusBadge(text: post.status.label, tint: post.status.tint, background: post.status.background)
                    Text(statusText)
                        .font(.caption)
                        .foregroundStyle(DS.textSecondary)
                }

                if !post.caption.isEmpty {
                    Text(post.caption).font(.subheadline).lineSpacing(4)
                }

                SectionTitle(text: "この投稿への反応")
                HStack(spacing: DS.sp3) {
                    reactionBox("♡ \(post.likes)", "共感された")
                    reactionBox("🔖 \(saves)", "行きたい場所として\n保存された")
                }

                NoticeCard(text: "「保存された数」は、この投稿をきっかけにスポットが保存された件数です。スポット詳細から直接保存された分は含まれません。")

                NavigationLink {
                    SpotDetailView(spotID: spot.id)
                } label: {
                    SpotRow(spot: spot)
                }
                .buttonStyle(.plain)

                Button(role: .destructive) {
                    showDeleteConfirm = true
                } label: {
                    Label("投稿を削除する", systemImage: "trash")
                        .frame(maxWidth: .infinity, minHeight: 36)
                }
                .buttonStyle(.bordered)
                .confirmationDialog("投稿を削除しますか？\n投稿と公開画像は24時間以内に削除され、この投稿へのいいね・保存の帰属は無効になります。この操作は取り消せません。",
                                    isPresented: $showDeleteConfirm, titleVisibility: .visible) {
                    Button("削除する", role: .destructive) {
                        app.deleteMyPost(post.id)
                        dismiss()
                    }
                    Button("やめる", role: .cancel) {}
                }

                Text("公開後の編集はできません。修正する場合は削除して再作成してください")
                    .font(.caption2)
                    .foregroundStyle(DS.textSecondary)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
            }
            .padding(DS.sp4)
        }
    }

    private func reactionBox(_ number: String, _ label: String) -> some View {
        VStack(spacing: 3) {
            Text(number).font(.title3.weight(.black))
            Text(label)
                .font(.caption2)
                .foregroundStyle(DS.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, DS.sp3)
        .background(DS.surface, in: RoundedRectangle(cornerRadius: DS.rCard, style: .continuous))
    }
}

// MARK: - 設定（BLOCK / 通知なし: IMPACT-003 / アカウント削除: DEL-001）

struct SettingsSheet: View {
    @EnvironmentObject var app: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var showDeleteConfirm = false

    var body: some View {
        NavigationStack {
            List {
                Button {
                    app.toast("ニックネームは7日間に1回まで変更できます")
                } label: {
                    Label("ニックネームを変更", systemImage: "pencil")
                }
                Button {
                    app.toast("ブロック中のユーザーはいません")
                } label: {
                    Label("ブロックしたユーザー", systemImage: "nosign")
                }
                Button {
                    app.toast("通知はMVPでは提供していません（アプリ内でお知らせします）")
                } label: {
                    Label("通知", systemImage: "bell")
                }
                Button {
                    app.toast("利用規約・プライバシーポリシーを表示します（モック）")
                } label: {
                    Label("規約・ポリシー", systemImage: "doc.text")
                }
                Button(role: .destructive) {
                    showDeleteConfirm = true
                } label: {
                    Label("アカウントを削除", systemImage: "trash")
                        .foregroundStyle(DS.danger)
                }
            }
            .foregroundStyle(DS.textPrimary)
            .navigationTitle("設定")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("閉じる") { dismiss() }
                }
            }
            .confirmationDialog("アカウントを削除しますか？\n・すぐにログインと書き込みが停止されます\n・投稿・写真・保存は30日以内に削除されます\n・参加中のお出かけはOWNER移譲または削除されます\nこの操作は取り消せません。",
                                isPresented: $showDeleteConfirm, titleVisibility: .visible) {
                Button("削除する", role: .destructive) {
                    dismiss()
                    app.deleteAccount()
                }
                Button("やめる", role: .cancel) {}
            }
        }
    }
}
