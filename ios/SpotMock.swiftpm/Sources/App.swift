import SwiftUI

@main
struct SpotMockApp: App {
    @StateObject private var app = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(app)
                .tint(DS.accent)
        }
    }
}

// MARK: - ルート（§11.1 5タブ + 共通シート・トースト）

struct RootView: View {
    @EnvironmentObject var app: AppState

    var body: some View {
        TabView(selection: $app.selectedTab) {
            NavigationStack { HomeView() }
                .tabItem { Label("ホーム", systemImage: "house.fill") }
                .tag(AppTab.home)

            NavigationStack { MapTabView() }
                .tabItem { Label("マップ", systemImage: "map.fill") }
                .tag(AppTab.map)

            NavigationStack { SavedView() }
                .tabItem { Label("保存", systemImage: "bookmark.fill") }
                .tag(AppTab.saved)

            NavigationStack { OutingListView() }
                .tabItem { Label("お出かけ", systemImage: "backpack.fill") }
                .tag(AppTab.outing)

            NavigationStack { MeView() }
                .tabItem { Label("自分", systemImage: "person.crop.circle.fill") }
                .tag(AppTab.me)
        }
        // ログイン要求（AUTH-001: 閲覧は匿名可、書込で要求）
        .sheet(item: $app.loginPrompt) { prompt in
            LoginPromptSheet(prompt: prompt)
                .presentationDetents([.height(300)])
        }
        // 年齢同意・ニックネーム（AUTH-003 / PROF-001）
        .fullScreenCover(item: $app.authCover) { cover in
            switch cover {
            case .consent: ConsentView()
            case .nickname: NicknameView()
            }
        }
        // 保存完了シート（SAVE-006）
        .sheet(item: $app.saveDone) { info in
            SaveDoneSheet(info: info)
                .presentationDetents([.height(420)])
        }
        // お出かけ作成（OUT-001）
        .sheet(item: $app.outingCreation) { seed in
            NavigationStack { CreateOutingView(spotID: seed.spotID) }
        }
        // 公開投稿フロー（POST-001〜004）
        .sheet(item: $app.publishSeed) { seed in
            NavigationStack { PublishFlowView(seed: seed) }
                .interactiveDismissDisabled()
        }
        // トースト
        .overlay(alignment: .bottom) {
            if let text = app.toastText {
                Text(text)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, DS.sp4)
                    .padding(.vertical, 11)
                    .background(.black.opacity(0.85), in: Capsule())
                    .padding(.bottom, 64)
                    .padding(.horizontal, DS.sp5)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeOut(duration: 0.25), value: app.toastText)
    }
}

// MARK: - 保存完了シート（SAVE-006: 次の一手を提示。お出かけ作成は任意）

struct SaveDoneSheet: View {
    @EnvironmentObject var app: AppState
    @Environment(\.dismiss) private var dismiss
    let info: SaveDoneInfo

    var body: some View {
        let spot = app.spot(info.spotID)
        VStack(alignment: .leading, spacing: DS.sp3) {
            Text("保存しました")
                .font(.title3.weight(.bold))
                .padding(.top, DS.sp4)
            Text("「\(spot.name)」を行きたい場所に追加しました。")
                .font(.footnote)
                .foregroundStyle(DS.textSecondary)
            Text(info.sourcePostID != nil
                 ? "（この投稿をきっかけとした保存として記録 / sourcePostId）"
                 : "（スポット詳細からの直接保存のため投稿への帰属なし）")
                .font(.caption2)
                .foregroundStyle(.tertiary)

            Button {
                dismiss()
                app.openMap(.bookmarks)
            } label: {
                Label("地図で見る", systemImage: "map")
                    .frame(maxWidth: .infinity, minHeight: 30)
            }
            .buttonStyle(.borderedProminent)

            Button {
                dismiss()
                app.openMap(.aroundSpot(info.spotID))
            } label: {
                Label("周辺を見る", systemImage: "mappin.and.ellipse")
                    .frame(maxWidth: .infinity, minHeight: 30)
            }
            .buttonStyle(.bordered)

            Button {
                dismiss()
                let spotID = info.spotID
                Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 450_000_000)
                    app.startOutingCreation(spotID: spotID)
                }
            } label: {
                Label("この場所でお出かけを作る", systemImage: "backpack")
                    .frame(maxWidth: .infinity, minHeight: 30)
            }
            .buttonStyle(.bordered)

            Button("閉じる") { dismiss() }
                .frame(maxWidth: .infinity)
                .foregroundStyle(DS.textSecondary)
                .padding(.top, DS.sp1)
        }
        .padding(.horizontal, DS.sp5)
        .presentationDragIndicator(.visible)
    }
}
