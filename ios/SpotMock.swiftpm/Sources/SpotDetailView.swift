import SwiftUI
import MapKit

// MARK: - スポット詳細（SPOT-004 / §6.5: Hero写真→基本情報→地図→周辺）

struct SpotDetailView: View {
    @EnvironmentObject var app: AppState
    let spotID: String
    @State private var showDirections = false

    var body: some View {
        let spot = app.spot(spotID)
        let saved = app.isSaved(spot.id)
        let relatedPosts = MockData.posts.filter { $0.spotID == spot.id }
        let nearby = MockData.spots.filter { $0.id != spot.id }.prefix(5)

        ScrollView {
            VStack(alignment: .leading, spacing: DS.sp4) {
                PhotoPlaceholder(colors: spot.colors, emoji: spot.emoji, emojiSize: 64, showScrim: true)
                    .aspectRatio(4.0/5.0, contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: DS.rMedia, style: .continuous))

                VStack(alignment: .leading, spacing: 6) {
                    Text(spot.name).font(.title2.weight(.heavy))
                    HStack(spacing: DS.sp3) {
                        Label(spot.area, systemImage: "mappin")
                        Label(spot.category, systemImage: "tag")
                        if saved {
                            Label("保存済み", systemImage: "bookmark.fill")
                                .foregroundStyle(DS.saved)
                        }
                    }
                    .font(.caption)
                    .foregroundStyle(DS.textSecondary)
                }

                HStack(spacing: DS.sp3) {
                    Button {
                        // スポット詳細からの直接保存は帰属なし（ATTR-002 / SAVE-002）
                        app.toggleSave(spotID: spot.id, sourcePostID: nil)
                    } label: {
                        Label(saved ? "保存済み" : "保存する", systemImage: "bookmark.fill")
                            .font(.subheadline.weight(.bold))
                            .frame(maxWidth: .infinity, minHeight: 36)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(saved ? DS.saved : DS.accent)

                    Button {
                        showDirections = true
                    } label: {
                        Label("行き方", systemImage: "arrow.triangle.turn.up.right.diamond")
                            .font(.subheadline.weight(.bold))
                            .frame(maxWidth: .infinity, minHeight: 36)
                    }
                    .buttonStyle(.bordered)
                }

                VStack(spacing: 0) {
                    infoRow("紹介", spot.desc)
                    Divider().padding(.leading, DS.sp4)
                    infoRow("営業", spot.hours)
                    Divider().padding(.leading, DS.sp4)
                    infoRow("予算", spot.price)
                    Divider().padding(.leading, DS.sp4)
                    infoRow("アクセス", spot.station)
                }
                .background(DS.surface, in: RoundedRectangle(cornerRadius: DS.rCard, style: .continuous))

                // ミニ地図（タップで独立マップへ文脈を引き継ぐ: MAP-003）
                Map(initialPosition: .region(MKCoordinateRegion(
                    center: spot.coordinate,
                    span: MKCoordinateSpan(latitudeDelta: 0.012, longitudeDelta: 0.012)))) {
                    Annotation(spot.name, coordinate: spot.coordinate) {
                        Text(spot.emoji)
                            .font(.body)
                            .padding(6)
                            .background(DS.accent, in: Circle())
                            .overlay(Circle().stroke(.white, lineWidth: 2))
                    }
                }
                .frame(height: 170)
                .clipShape(RoundedRectangle(cornerRadius: DS.rCard, style: .continuous))
                .allowsHitTesting(false)

                Button {
                    app.openMap(.aroundSpot(spot.id))
                } label: {
                    Label("周辺を見る", systemImage: "mappin.and.ellipse")
                        .frame(maxWidth: .infinity, minHeight: 34)
                }
                .buttonStyle(.bordered)

                if relatedPosts.isEmpty {
                    SectionTitle(text: "このスポットの投稿")
                    Text("まだ投稿がありません。最初のおすすめを投稿してみませんか？")
                        .font(.footnote)
                        .foregroundStyle(DS.textSecondary)
                } else {
                    SectionTitle(text: "このスポットの投稿（\(relatedPosts.count)）")
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: DS.sp3) {
                            ForEach(relatedPosts) { post in
                                NavigationLink {
                                    PostDetailView(postID: post.id)
                                } label: {
                                    VStack(alignment: .leading, spacing: 4) {
                                        PhotoPlaceholder(colors: spot.colors, emoji: spot.emoji, emojiSize: 34)
                                            .frame(width: 130, height: 130)
                                            .clipShape(RoundedRectangle(cornerRadius: DS.rCard, style: .continuous))
                                        Text("@\(post.author)")
                                            .font(.caption.weight(.bold))
                                            .foregroundStyle(DS.textPrimary)
                                        Text("♡ \(post.baseLikes)")
                                            .font(.caption2)
                                            .foregroundStyle(DS.textSecondary)
                                    }
                                }
                            }
                        }
                    }
                }

                SectionTitle(text: "周辺のスポット")
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: DS.sp3) {
                        ForEach(Array(nearby)) { near in
                            NavigationLink {
                                SpotDetailView(spotID: near.id)
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    PhotoPlaceholder(colors: near.colors, emoji: near.emoji, emojiSize: 34)
                                        .frame(width: 130, height: 130)
                                        .clipShape(RoundedRectangle(cornerRadius: DS.rCard, style: .continuous))
                                    Text(near.name)
                                        .font(.caption.weight(.bold))
                                        .foregroundStyle(DS.textPrimary)
                                        .lineLimit(1)
                                    Text(near.area)
                                        .font(.caption2)
                                        .foregroundStyle(DS.textSecondary)
                                }
                                .frame(width: 130)
                            }
                        }
                    }
                }

                Button("情報の誤りを報告する（閉店・重複・誤情報）") {
                    app.toast("報告を受け付けました")
                }
                .font(.footnote)
                .foregroundStyle(DS.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, DS.sp2)
            }
            .padding(DS.sp4)
        }
        .background(DS.canvas)
        .navigationTitle(spot.name)
        .navigationBarTitleDisplayMode(.inline)
        // MAP-005: 経路案内は外部地図アプリへ引き渡す
        .confirmationDialog("行き方（外部の地図アプリで開きます）", isPresented: $showDirections, titleVisibility: .visible) {
            Button("マップアプリで開く") { openInMaps(spot) }
            Button("徒歩ルートを見る") { openInMaps(spot) }
            Button("キャンセル", role: .cancel) {}
        }
    }

    private func infoRow(_ key: String, _ value: String) -> some View {
        HStack(alignment: .top, spacing: DS.sp3) {
            Text(key)
                .font(.caption)
                .foregroundStyle(DS.textSecondary)
                .frame(width: 64, alignment: .leading)
            Text(value)
                .font(.footnote)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(DS.sp4)
    }

    private func openInMaps(_ spot: Spot) {
        // 目的地の名称と座標だけを引き渡す（独自ターンバイターンなし）
        let item = MKMapItem(placemark: MKPlacemark(coordinate: spot.coordinate))
        item.name = spot.name
        item.openInMaps()
    }
}
