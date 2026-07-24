import SwiftUI

// MARK: - ホーム（DISC-001〜002: 上部検索 + 写真中心フィード。動画はP0非表示）

struct HomeView: View {
    @EnvironmentObject var app: AppState

    var body: some View {
        ScrollView {
            LazyVStack(spacing: DS.sp5) {
                NavigationLink {
                    SearchView()
                } label: {
                    HStack(spacing: DS.sp2) {
                        Image(systemName: "magnifyingglass")
                        Text("スポット名・エリア・雰囲気で探す")
                        Spacer()
                    }
                    .font(.subheadline)
                    .foregroundStyle(DS.textSecondary)
                    .padding(.horizontal, DS.sp4)
                    .frame(height: 46)
                    .background(DS.surface, in: Capsule())
                    .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
                }
                .padding(.horizontal, DS.sp4)

                ForEach(MockData.posts) { post in
                    FeedCard(post: post)
                }

                StateCanvasView(
                    art: "🔭",
                    title: "今日の新着はここまで",
                    message: "気になるエリアを検索してみましょう"
                )
            }
            .padding(.vertical, DS.sp3)
        }
        .background(DS.canvas)
        .navigationTitle("ホーム")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - 投稿カード（保存を主要CTAとする: DISC-002）

struct FeedCard: View {
    @EnvironmentObject var app: AppState
    let post: PublicPost

    var body: some View {
        let spot = app.spot(post.spotID)
        let liked = app.likedPostIDs.contains(post.id)
        let saved = app.isSaved(spot.id)

        VStack(spacing: 0) {
            NavigationLink {
                PostDetailView(postID: post.id)
            } label: {
                PhotoPlaceholder(colors: spot.colors, emoji: spot.emoji, emojiSize: 64, showScrim: true)
                    .aspectRatio(4.0/5.0, contentMode: .fit)
                    .overlay(alignment: .bottomLeading) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(spot.name)
                                .font(.headline.weight(.heavy))
                            Text("\(spot.area)・\(post.month)撮影 ｜ @\(post.author)\(post.isOfficial ? " ✅" : "")")
                                .font(.caption)
                                .opacity(0.92)
                        }
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.4), radius: 6)
                        .padding(DS.sp4)
                    }
            }

            HStack(spacing: DS.sp2) {
                Button {
                    app.toggleLike(postID: post.id)
                } label: {
                    Label("\(app.likeCount(post))", systemImage: liked ? "heart.fill" : "heart")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(liked ? Color(hex: 0xE0426B) : DS.textSecondary)
                }
                .buttonStyle(.plain)

                NavigationLink {
                    SpotDetailView(spotID: spot.id)
                } label: {
                    Label("この場所を見る", systemImage: "mappin.circle")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(DS.textSecondary)
                }

                Spacer()

                Button {
                    // 投稿カードからの保存は sourcePostId を記録（ATTR-001）
                    app.toggleSave(spotID: spot.id, sourcePostID: post.id)
                } label: {
                    Label(saved ? "保存済み" : "保存", systemImage: "bookmark.fill")
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, DS.sp4)
                        .padding(.vertical, 9)
                        .background(saved ? DS.saved : DS.accent, in: Capsule())
                }
                .buttonStyle(.plain)
            }
            .padding(DS.sp3)
            .background(DS.surface)
        }
        .clipShape(RoundedRectangle(cornerRadius: DS.rMedia, style: .continuous))
        .shadow(color: .black.opacity(0.07), radius: 12, y: 4)
        .padding(.horizontal, DS.sp4)
    }
}

// MARK: - 投稿詳細（LIKE-001 / 通報導線: REPORT-001）

struct PostDetailView: View {
    @EnvironmentObject var app: AppState

    let postID: String

    var body: some View {
        let post = MockData.posts.first(where: { $0.id == postID }) ?? MockData.posts[0]
        let spot = app.spot(post.spotID)
        let liked = app.likedPostIDs.contains(post.id)
        let saved = app.isSaved(spot.id)

        ScrollView {
            VStack(alignment: .leading, spacing: DS.sp4) {
                PhotoPlaceholder(colors: spot.colors, emoji: spot.emoji, emojiSize: 64, showScrim: true)
                    .aspectRatio(4.0/5.0, contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: DS.rMedia, style: .continuous))

                HStack(spacing: DS.sp3) {
                    Circle()
                        .fill(Color(hex: 0xC9D4E2))
                        .frame(width: 40, height: 40)
                        .overlay(Text(post.isOfficial ? "🏢" : "🙂"))
                    VStack(alignment: .leading, spacing: 2) {
                        NavigationLink {
                            PublicProfileView(author: post.author)
                        } label: {
                            Text("@\(post.author)\(post.isOfficial ? " ✅" : "")")
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(DS.textPrimary)
                        }
                        Text("\(post.month)撮影")
                            .font(.caption2)
                            .foregroundStyle(DS.textSecondary)
                    }
                    Spacer()
                    Button {
                        app.toggleLike(postID: post.id)
                    } label: {
                        Label("\(app.likeCount(post))", systemImage: liked ? "heart.fill" : "heart")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(liked ? Color(hex: 0xE0426B) : DS.textSecondary)
                    }
                }

                Text(post.caption)
                    .font(.subheadline)
                    .lineSpacing(5)

                NavigationLink {
                    SpotDetailView(spotID: spot.id)
                } label: {
                    SpotRow(spot: spot)
                }
                .buttonStyle(.plain)

                Button {
                    // 投稿詳細からの保存は sourcePostId を記録（ATTR-001）
                    app.toggleSave(spotID: spot.id, sourcePostID: post.id)
                } label: {
                    Label(saved ? "保存済み（タップで解除）" : "この場所を保存する", systemImage: "bookmark.fill")
                        .font(.body.weight(.bold))
                        .frame(maxWidth: .infinity, minHeight: 40)
                }
                .buttonStyle(.borderedProminent)
                .tint(saved ? DS.saved : DS.accent)

                Text("この投稿から保存すると、投稿者に「保存された数」として匿名で集計されます")
                    .font(.caption2)
                    .foregroundStyle(DS.textSecondary)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)

                Button("この投稿を通報する") {
                    app.toast("通報を受け付けました。通常2営業日以内に確認します")
                }
                .font(.footnote)
                .foregroundStyle(DS.textSecondary)
                .frame(maxWidth: .infinity)
            }
            .padding(DS.sp4)
        }
        .background(DS.canvas)
        .navigationTitle("投稿")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - 公開プロフィール（PROF-003: 公開投稿のみ表示）

struct PublicProfileView: View {
    @EnvironmentObject var app: AppState
    let author: String

    var body: some View {
        let posts = MockData.posts.filter { $0.author == author }

        ScrollView {
            VStack(alignment: .leading, spacing: DS.sp4) {
                HStack(spacing: DS.sp3) {
                    Circle()
                        .fill(Color(hex: 0xC9D4E2))
                        .frame(width: 60, height: 60)
                        .overlay(Text("🙂").font(.title2))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("@\(author)").font(.title3.weight(.bold))
                        Text("公開投稿 \(posts.count)件")
                            .font(.caption)
                            .foregroundStyle(DS.textSecondary)
                    }
                }

                Text("他のユーザーには公開投稿だけが表示されます。保存や参加中のお出かけは表示されません。")
                    .font(.caption2)
                    .foregroundStyle(DS.textSecondary)

                LazyVGrid(columns: [GridItem(.flexible(), spacing: DS.sp3), GridItem(.flexible())], spacing: DS.sp3) {
                    ForEach(posts) { post in
                        let spot = app.spot(post.spotID)
                        NavigationLink {
                            PostDetailView(postID: post.id)
                        } label: {
                            VStack(alignment: .leading, spacing: 5) {
                                PhotoPlaceholder(colors: spot.colors, emoji: spot.emoji, emojiSize: 40)
                                    .aspectRatio(1, contentMode: .fit)
                                    .clipShape(RoundedRectangle(cornerRadius: DS.rCard, style: .continuous))
                                Text(spot.name)
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(DS.textPrimary)
                                    .lineLimit(1)
                                Text("♡ \(post.baseLikes)")
                                    .font(.caption2)
                                    .foregroundStyle(DS.textSecondary)
                            }
                        }
                    }
                }

                Button("このユーザーをブロック・通報") {
                    app.toast("ブロックしました。互いの投稿・プロフィールは表示されなくなります")
                }
                .font(.footnote)
                .foregroundStyle(DS.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.top, DS.sp4)
            }
            .padding(DS.sp4)
        }
        .background(DS.canvas)
        .navigationTitle("@\(author)")
        .navigationBarTitleDisplayMode(.inline)
    }
}
