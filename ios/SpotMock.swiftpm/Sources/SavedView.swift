import SwiftUI

// MARK: - 保存タブ（SAVE-007〜009: 一覧・地図切替、保存は本人だけに表示）

struct SavedView: View {
    @EnvironmentObject var app: AppState

    var body: some View {
        Group {
            if !app.isLoggedIn || app.bookmarks.isEmpty {
                ScrollView {
                    StateCanvasView(
                        art: "🔖",
                        title: "行きたい場所を集めよう",
                        message: "気になったスポットを保存すると、一覧と地図で\nいつでも見返して比較できます。\n保存はあなただけに表示されます。",
                        actionTitle: "スポットを探す"
                    ) {
                        app.selectedTab = .home
                    }
                    .padding(.top, 60)
                }
            } else {
                savedList
            }
        }
        .background(DS.canvas)
        .navigationTitle("保存")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if app.isLoggedIn && !app.bookmarks.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        app.openMap(.bookmarks)
                    } label: {
                        Label("地図", systemImage: "map")
                    }
                }
            }
        }
    }

    private var savedList: some View {
        ScrollView {
            LazyVStack(spacing: DS.sp2) {
                // 保存日時の新しい順（SAVE-009）
                ForEach(app.bookmarks.sorted(by: { $0.createdAt > $1.createdAt })) { bookmark in
                    let spot = app.spot(bookmark.spotID)
                    NavigationLink {
                        SpotDetailView(spotID: spot.id)
                    } label: {
                        SpotRow(
                            spot: spot,
                            subtitle: bookmark.sourcePostID != nil
                                ? "\(spot.area)・\(spot.category)\n投稿きっかけの保存"
                                : "\(spot.area)・\(spot.category)"
                        )
                    }
                    .buttonStyle(.plain)
                }

                Button {
                    app.startOutingCreation(spotID: nil)
                } label: {
                    Label("保存した場所からお出かけを作る", systemImage: "backpack")
                        .font(.subheadline.weight(.bold))
                        .frame(maxWidth: .infinity, minHeight: 40)
                }
                .buttonStyle(.borderedProminent)
                .padding(.top, DS.sp3)
            }
            .padding(DS.sp4)
        }
    }
}
