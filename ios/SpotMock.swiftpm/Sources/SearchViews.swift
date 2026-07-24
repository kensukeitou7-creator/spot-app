import SwiftUI

// MARK: - 検索（SRCH-001: 2文字以上 / SRCH-002: 固定6カテゴリー / SRCH-003: 位置情報は任意）

struct SearchView: View {
    @EnvironmentObject var app: AppState
    @State private var query = ""
    @State private var showResults = false
    @State private var resultQuery = ""
    @State private var resultCategory: String? = nil

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DS.sp3) {
                HStack(spacing: DS.sp2) {
                    TextField("2文字以上で検索", text: $query)
                        .textFieldStyle(.plain)
                        .padding(.horizontal, DS.sp4)
                        .frame(height: 46)
                        .background(DS.surface, in: Capsule())
                        .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
                        .onSubmit { search(query: query, category: nil) }
                    Button("検索") { search(query: query, category: nil) }
                        .font(.subheadline.weight(.bold))
                }

                SectionTitle(text: "カテゴリーから探す")
                FlowChips(items: MockData.categories) { cat in
                    search(query: "", category: cat)
                }

                SectionTitle(text: "エリアから探す")
                FlowChips(items: MockData.areas) { area in
                    search(query: area, category: nil)
                }

                SectionTitle(text: "現在地から")
                Button {
                    app.openMap(.nearbyCurrentLocation)
                } label: {
                    Label("現在地周辺をマップで探す", systemImage: "location")
                        .frame(maxWidth: .infinity, minHeight: 34)
                }
                .buttonStyle(.bordered)

                Text("位置情報は「現在地を使う」を選んだときにだけ許可をお願いします")
                    .font(.caption2)
                    .foregroundStyle(DS.textSecondary)
            }
            .padding(DS.sp4)
        }
        .background(DS.canvas)
        .navigationTitle("検索")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $showResults) {
            SearchResultsView(query: resultQuery, category: resultCategory)
        }
    }

    private func search(query q: String, category: String?) {
        let trimmed = q.trimmingCharacters(in: .whitespaces)
        if category == nil && trimmed.count == 1 {
            app.toast("2文字以上で入力してください")
            return
        }
        resultQuery = trimmed
        resultCategory = category
        app.lastSearchQuery = category ?? trimmed
        showResults = true
    }
}

// 単純な折返しチップ（LazyVGridで代替）
struct FlowChips: View {
    let items: [String]
    let onTap: (String) -> Void

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 108), spacing: DS.sp2)], spacing: DS.sp2) {
            ForEach(items, id: \.self) { item in
                Button {
                    onTap(item)
                } label: {
                    Text(item)
                        .font(.footnote.weight(.semibold))
                        .lineLimit(1)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(DS.surface, in: Capsule())
                        .overlay(Capsule().stroke(DS.line, lineWidth: 1))
                        .foregroundStyle(DS.textSecondary)
                }
            }
        }
    }
}

// MARK: - 検索結果（写真中心一覧 + 地図切替: SRCH / MAP-003）

struct SearchResultsView: View {
    @EnvironmentObject var app: AppState
    let query: String
    let category: String?

    private var hits: [Spot] {
        MockData.spots.filter { spot in
            let okCategory = category == nil || spot.category == category
            let okQuery = query.count < 2
                || spot.name.contains(query) || spot.area.contains(query)
                || spot.category.contains(query) || spot.desc.contains(query)
            return okCategory && okQuery
        }
    }

    var body: some View {
        Group {
            if hits.isEmpty {
                ScrollView {
                    StateCanvasView(
                        art: "🌫️",
                        title: "見つかりませんでした",
                        message: "条件を変えるか、エリアを広げて探してみましょう。\nお探しのスポットがない場合は候補申請できます。",
                        actionTitle: "スポットの追加を申請"
                    ) {
                        app.toast("スポット候補申請を受け付けました（運営確認後に追加されます）")
                    }
                }
            } else {
                ScrollView {
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: DS.sp3), GridItem(.flexible())], spacing: DS.sp3) {
                        ForEach(hits) { spot in
                            NavigationLink {
                                SpotDetailView(spotID: spot.id)
                            } label: {
                                VStack(alignment: .leading, spacing: 5) {
                                    PhotoPlaceholder(colors: spot.colors, emoji: spot.emoji, emojiSize: 40)
                                        .aspectRatio(1, contentMode: .fit)
                                        .clipShape(RoundedRectangle(cornerRadius: DS.rCard, style: .continuous))
                                    Text(spot.name)
                                        .font(.caption.weight(.bold))
                                        .foregroundStyle(DS.textPrimary)
                                        .lineLimit(2)
                                        .multilineTextAlignment(.leading)
                                    Text("\(spot.area)・\(spot.category)\(app.isSaved(spot.id) ? "・保存済み" : "")")
                                        .font(.caption2)
                                        .foregroundStyle(DS.textSecondary)
                                        .lineLimit(1)
                                }
                            }
                        }
                    }
                    .padding(DS.sp4)
                }
            }
        }
        .background(DS.canvas)
        .navigationTitle("\(category ?? query)（\(hits.count)件）")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    app.openMap(.searchResults(query: category ?? query, spotIDs: hits.map(\.id)))
                } label: {
                    Label("地図で見る", systemImage: "map")
                }
            }
        }
    }
}
