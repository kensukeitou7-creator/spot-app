import SwiftUI
import MapKit

// MARK: - 独立マップタブ（MAP-001〜005 / §6.2 MapContext）

struct MapTabView: View {
    @EnvironmentObject var app: AppState
    @State private var camera: MapCameraPosition = .region(defaultRegion)
    @State private var selectedSpotID: String? = nil
    @State private var showLocationDialog = false
    @State private var detailSpotID: String? = nil

    static let defaultRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 35.676, longitude: 139.73),
        span: MKCoordinateSpan(latitudeDelta: 0.19, longitudeDelta: 0.19))

    private var visibleSpots: [Spot] {
        switch app.mapContext {
        case .searchResults(_, let ids):
            return MockData.spots.filter { ids.contains($0.id) }
        case .bookmarks:
            return MockData.spots.filter { app.isSaved($0.id) }
        default:
            return MockData.spots
        }
    }

    var body: some View {
        Group {
            if app.mapContext == .initial {
                // 初回はOS権限を出さず選択肢を提示（MAP-002）
                initialChooser
            } else {
                mapBody
            }
        }
        .navigationTitle("マップ")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: app.mapContext) { _, newContext in
            focusCamera(for: newContext)
        }
        .sheet(item: Binding(
            get: { detailSpotID.map { SheetSpot(id: $0) } },
            set: { detailSpotID = $0?.id }
        )) { sheetSpot in
            NavigationStack { SpotDetailView(spotID: sheetSpot.id) }
        }
    }

    private struct SheetSpot: Identifiable { let id: String }

    // MARK: 初回チューザー

    private var initialChooser: some View {
        VStack(spacing: DS.sp3) {
            Spacer()
            Text("🗺️").font(.system(size: 52))
            Text("どこから探しますか？").font(.headline.weight(.bold))
            Text("位置情報は「現在地を使う」を選んだときにだけ\n使用の許可をお願いします")
                .font(.footnote)
                .foregroundStyle(DS.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(4)

            Button {
                showLocationDialog = true
            } label: {
                Label("現在地を使う", systemImage: "location.fill")
                    .frame(maxWidth: .infinity, minHeight: 40)
            }
            .buttonStyle(.borderedProminent)

            Button {
                app.mapContext = .area("東京都23区")
            } label: {
                Label("エリアを選ぶ", systemImage: "map")
                    .frame(maxWidth: .infinity, minHeight: 40)
            }
            .buttonStyle(.bordered)
            Spacer()
        }
        .padding(.horizontal, DS.sp6)
        .background(DS.canvas)
        // 位置情報許可のモック（実装ではCLLocationManagerの使用中権限）
        .confirmationDialog("\"スポット\"に位置情報の使用を許可しますか？\n現在地周辺のスポット表示にだけ使用します。",
                            isPresented: $showLocationDialog, titleVisibility: .visible) {
            Button("Appの使用中は許可") { app.mapContext = .nearbyCurrentLocation }
            Button("許可しない") {
                app.mapContext = .area("東京都23区")
                app.toast("駅名・エリア検索でも周辺スポットを探せます")
            }
        }
    }

    // MARK: マップ本体

    private var mapBody: some View {
        Map(position: $camera) {
            ForEach(visibleSpots) { spot in
                Annotation(spot.name, coordinate: spot.coordinate) {
                    pinView(spot: spot)
                }
            }
            if app.mapContext == .nearbyCurrentLocation {
                Annotation("現在地", coordinate: CLLocationCoordinate2D(latitude: 35.6650, longitude: 139.7300)) {
                    Circle()
                        .fill(Color(hex: 0x2F80ED))
                        .frame(width: 16, height: 16)
                        .overlay(Circle().stroke(.white, lineWidth: 3))
                        .shadow(color: Color(hex: 0x2F80ED).opacity(0.4), radius: 8)
                }
            }
        }
        .overlay(alignment: .top) { topControls }
        .overlay(alignment: .bottom) {
            if let id = selectedSpotID {
                SpotPeekCard(spotID: id) {
                    detailSpotID = id
                } onDismiss: {
                    selectedSpotID = nil
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(duration: 0.3), value: selectedSpotID)
    }

    private func pinView(spot: Spot) -> some View {
        let saved = app.isSaved(spot.id)
        let selected = selectedSpotID == spot.id
        // 保存済みは色 + 形（角丸四角）で区別（MAP-004: 色だけに依存しない）
        return Button {
            selectedSpotID = spot.id
        } label: {
            Text(spot.emoji)
                .font(.system(size: selected ? 18 : 14))
                .padding(selected ? 8 : 6)
                .background(
                    saved ? AnyShapeStyle(DS.saved) : AnyShapeStyle(DS.accent),
                    in: saved ? AnyShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                              : AnyShape(Circle())
                )
                .overlay {
                    if saved {
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .stroke(.white, lineWidth: 2)
                    } else {
                        Circle().stroke(.white, lineWidth: 2)
                    }
                }
                .shadow(color: .black.opacity(0.25), radius: 4, y: 2)
        }
        .buttonStyle(.plain)
    }

    private var topControls: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: DS.sp2) {
                if let label = app.mapContext.label {
                    Text(label)
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, DS.sp3)
                        .padding(.vertical, 8)
                        .background(DS.accent, in: Capsule())
                }
                Button {
                    // カメラ範囲での明示的な再検索（技術仕様 §11.5）
                    app.toast("このエリアを再検索しました（表示範囲をサーバーへ送信）")
                } label: {
                    Label("このエリアを検索", systemImage: "arrow.clockwise")
                        .font(.footnote.weight(.bold))
                        .padding(.horizontal, DS.sp3)
                        .padding(.vertical, 8)
                        .background(.white, in: Capsule())
                        .shadow(color: .black.opacity(0.12), radius: 6, y: 2)
                }
                Button {
                    app.mapContext = .bookmarks
                } label: {
                    Label("保存", systemImage: "bookmark.fill")
                        .font(.footnote.weight(.semibold))
                        .padding(.horizontal, DS.sp3)
                        .padding(.vertical, 8)
                        .background(.white, in: Capsule())
                        .shadow(color: .black.opacity(0.12), radius: 6, y: 2)
                }
            }
            .padding(DS.sp3)
        }
    }

    private func focusCamera(for context: MapContext) {
        selectedSpotID = nil
        switch context {
        case .aroundSpot(let id):
            let spot = app.spot(id)
            camera = .region(MKCoordinateRegion(
                center: spot.coordinate,
                span: MKCoordinateSpan(latitudeDelta: 0.03, longitudeDelta: 0.03)))
            selectedSpotID = id
        case .nearbyCurrentLocation:
            camera = .region(MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: 35.6650, longitude: 139.7300),
                span: MKCoordinateSpan(latitudeDelta: 0.06, longitudeDelta: 0.06)))
        default:
            camera = .region(Self.defaultRegion)
        }
    }
}

// MARK: - SpotPeekCard（ピン選択と双方向同期する下部カード: §6.5）

struct SpotPeekCard: View {
    @EnvironmentObject var app: AppState
    let spotID: String
    let onDetail: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        let spot = app.spot(spotID)
        let saved = app.isSaved(spot.id)

        HStack(spacing: DS.sp3) {
            PhotoPlaceholder(colors: spot.colors, emoji: spot.emoji, emojiSize: 30)
                .frame(width: 84, height: 84)
                .clipShape(RoundedRectangle(cornerRadius: DS.rControl, style: .continuous))

            VStack(alignment: .leading, spacing: 5) {
                Text(spot.name).font(.subheadline.weight(.heavy)).lineLimit(1)
                Text("\(spot.area)・\(spot.category)\(saved ? "・保存済み" : "")")
                    .font(.caption2)
                    .foregroundStyle(DS.textSecondary)
                HStack(spacing: DS.sp2) {
                    Button(saved ? "解除" : "保存") {
                        // マップからの直接保存は帰属なし（ATTR-002）
                        app.toggleSave(spotID: spot.id, sourcePostID: nil)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(saved ? DS.saved : DS.accent)
                    .controlSize(.small)

                    Button("詳細", action: onDetail)
                        .buttonStyle(.bordered)
                        .controlSize(.small)

                    Button("行き方") {
                        app.toast("外部地図アプリへ引き渡します（モック）")
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(DS.sp3)
        .background(DS.surface, in: RoundedRectangle(cornerRadius: DS.rCard, style: .continuous))
        .shadow(color: .black.opacity(0.18), radius: 16, y: 6)
        .padding(DS.sp3)
        .overlay(alignment: .topTrailing) {
            Button {
                onDismiss()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.title3)
                    .foregroundStyle(.gray.opacity(0.5))
            }
            .padding(DS.sp4 + 4)
        }
    }
}
