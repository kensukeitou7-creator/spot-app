import SwiftUI

// MARK: - お出かけ一覧（OUT-001: 1人から / §7.4 状態表示）

struct OutingListView: View {
    @EnvironmentObject var app: AppState

    var body: some View {
        Group {
            if !app.isLoggedIn {
                ScrollView {
                    StateCanvasView(
                        art: "🎒",
                        title: "お出かけはログイン後に使えます",
                        message: "一人でも作れます。友達との候補決め・写真共有は\n必要なときだけ招待して使えます。",
                        actionTitle: "ログインして始める"
                    ) {
                        app.requireAuth("お出かけ機能の利用") { app.selectedTab = .outing }
                    }
                    .padding(.top, 60)
                }
            } else if app.outings.isEmpty {
                ScrollView {
                    StateCanvasView(
                        art: "🎒",
                        title: "まだお出かけがありません",
                        message: "保存したスポットから、一人でも気軽に作れます",
                        actionTitle: "お出かけを作る"
                    ) {
                        app.startOutingCreation(spotID: nil)
                    }
                    .padding(.top, 60)
                }
            } else {
                outingList
            }
        }
        .background(DS.canvas)
        .navigationTitle("お出かけ")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if app.isLoggedIn {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        app.startOutingCreation(spotID: nil)
                    } label: {
                        Label("新規作成", systemImage: "plus")
                    }
                }
            }
        }
    }

    private var outingList: some View {
        ScrollView {
            LazyVStack(spacing: DS.sp3) {
                ForEach(app.outings) { outing in
                    NavigationLink {
                        OutingDetailView(outingID: outing.id)
                    } label: {
                        outingCard(outing)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(DS.sp4)
        }
    }

    private func outingCard(_ outing: Outing) -> some View {
        let spotName = outing.selectedSpotID.map { app.spot($0).name } ?? "未定"
        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: DS.sp2) {
                StatusBadge(text: outing.state.label, tint: outing.state.tint, background: outing.state.background)
                Text(outing.title).font(.headline.weight(.bold))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            Text("📍 \(spotName) ｜ 📅 \(outing.dateLabel ?? "日程未定") ｜ 👥 \(outing.members.count)人\(outing.state == .reviewing ? " ｜ ⏳ 残り\(outing.daysLeft)日" : "")")
                .font(.caption)
                .foregroundStyle(DS.textSecondary)
        }
        .padding(DS.sp4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(DS.surface, in: RoundedRectangle(cornerRadius: DS.rCard, style: .continuous))
        .shadow(color: .black.opacity(0.05), radius: 8, y: 2)
    }
}

// MARK: - お出かけ作成（OUT-001: 必須は最初のスポットのみ。タイトル自動案・日程任意）

struct CreateOutingView: View {
    @EnvironmentObject var app: AppState
    @Environment(\.dismiss) private var dismiss
    let spotID: String

    @State private var title: String = ""
    @State private var hasDate = false
    @State private var date = Date()
    @State private var memo = ""

    var body: some View {
        let spot = app.spot(spotID)

        ScrollView {
            VStack(alignment: .leading, spacing: DS.sp4) {
                NoticeCard(text: "必須は最初のスポットだけ。日程・メンバーはあとから自由に決められます。一人のお出かけでも大丈夫。")

                SectionTitle(text: "行きたい場所")
                SpotRow(spot: spot)

                SectionTitle(text: "タイトル（自動案・編集できます）")
                TextField("タイトル", text: $title)
                    .padding(DS.sp3)
                    .background(DS.surface, in: RoundedRectangle(cornerRadius: DS.rControl, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: DS.rControl, style: .continuous).stroke(DS.line, lineWidth: 1.5))

                SectionTitle(text: "日程（任意・未定のままでOK）")
                Toggle("日程を決める", isOn: $hasDate)
                    .font(.subheadline)
                if hasDate {
                    DatePicker("日付", selection: $date, displayedComponents: .date)
                        .datePickerStyle(.compact)
                        .font(.subheadline)
                }

                SectionTitle(text: "メモ（任意・200文字まで）")
                TextField("持ちもの、集合場所など", text: $memo, axis: .vertical)
                    .lineLimit(2...4)
                    .padding(DS.sp3)
                    .background(DS.surface, in: RoundedRectangle(cornerRadius: DS.rControl, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: DS.rControl, style: .continuous).stroke(DS.line, lineWidth: 1.5))

                Button {
                    let formatter = DateFormatter()
                    formatter.locale = Locale(identifier: "ja_JP")
                    formatter.dateFormat = "M月d日(E)"
                    app.createOuting(
                        spotID: spotID,
                        title: title.trimmingCharacters(in: .whitespaces),
                        dateLabel: hasDate ? formatter.string(from: date) : nil,
                        memo: memo.isEmpty ? nil : memo)
                    dismiss()
                } label: {
                    Text("作成する")
                        .font(.body.weight(.bold))
                        .frame(maxWidth: .infinity, minHeight: 40)
                }
                .buttonStyle(.borderedProminent)
                .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty || title.count > 40)
            }
            .padding(DS.sp4)
        }
        .background(DS.canvas)
        .navigationTitle("お出かけを作る")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("キャンセル") { dismiss() }
            }
        }
        .onAppear {
            if title.isEmpty {
                let base = spot.name.components(separatedBy: " ").first ?? spot.name
                title = "\(base)へのお出かけ"
            }
        }
    }
}

// MARK: - お出かけ詳細（状態別: §7.4 / STATE-001〜004）

struct OutingDetailView: View {
    @EnvironmentObject var app: AppState
    @Environment(\.dismiss) private var dismiss
    let outingID: String

    @State private var showActivateConfirm = false
    @State private var showEndConfirm = false
    @State private var showCancelConfirm = false
    @State private var showInvite = false
    @State private var showAddCandidate = false
    @State private var showPhotoPicker = false
    @State private var showPurchase = false
    @State private var photoAction: PhotoActionTarget? = nil

    struct PhotoActionTarget: Identifiable {
        let id = UUID()
        let index: Int
    }

    var body: some View {
        Group {
            if let outing = app.outing(outingID) {
                content(outing)
            } else {
                StateCanvasView(art: "🌫️", title: "表示できません", message: "このお出かけは削除されたか、アクセスできません")
            }
        }
        .background(DS.canvas)
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func content(_ outing: Outing) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DS.sp4) {
                header(outing)
                switch outing.state {
                case .planning: planningBody(outing)
                case .active: activeBody(outing)
                case .reviewing: reviewingBody(outing)
                case .archived: archivedBody(outing)
                case .canceled:
                    NoticeCard(text: "このお出かけは中止されました。招待・候補・投票・写真追加は停止されています。")
                }
            }
            .padding(DS.sp4)
        }
        .navigationTitle(outing.title)
    }

    private func header(_ outing: Outing) -> some View {
        VStack(alignment: .leading, spacing: DS.sp2) {
            HStack(spacing: DS.sp2) {
                StatusBadge(text: outing.state.label, tint: outing.state.tint, background: outing.state.background)
                Label(outing.dateLabel ?? "日程未定", systemImage: "calendar")
                    .font(.caption)
                    .foregroundStyle(DS.textSecondary)
            }
            HStack(spacing: -8) {
                ForEach(outing.members) { member in
                    Circle()
                        .fill(member.isOwner ? Color(hex: 0xF5D9A8) : Color(hex: 0xC9D4E2))
                        .frame(width: 34, height: 34)
                        .overlay(Text(member.isOwner ? "👑" : "🙂").font(.footnote))
                        .overlay(Circle().stroke(.white, lineWidth: 2))
                }
                Text(outing.members.map(\.name).joined(separator: "・"))
                    .font(.caption)
                    .foregroundStyle(DS.textSecondary)
                    .padding(.leading, DS.sp4)
            }
            if let memo = outing.memo {
                Text("📝 \(memo)")
                    .font(.footnote)
                    .foregroundStyle(DS.textSecondary)
            }
        }
    }

    // MARK: PLANNING（CAND / VOTE / DATE）

    @ViewBuilder
    private func planningBody(_ outing: Outing) -> some View {
        SectionTitle(text: "スポット候補（\(outing.candidates.count)）")
        VStack(spacing: 0) {
            ForEach(outing.candidates) { candidate in
                candidateRow(outing: outing, candidate: candidate)
                if candidate.id != outing.candidates.last?.id {
                    Divider().padding(.leading, DS.sp4)
                }
            }
        }
        .background(DS.surface, in: RoundedRectangle(cornerRadius: DS.rCard, style: .continuous))

        Button {
            showAddCandidate = true
        } label: {
            Label("保存から候補を追加", systemImage: "plus")
                .frame(maxWidth: .infinity, minHeight: 34)
        }
        .buttonStyle(.bordered)
        .sheet(isPresented: $showAddCandidate) {
            AddCandidateSheet(outingID: outing.id)
                .presentationDetents([.medium, .large])
        }

        SectionTitle(text: "日程候補（任意）")
        if outing.dateCandidates.isEmpty {
            Text("日程は未定のままでも始められます")
                .font(.caption)
                .foregroundStyle(DS.textSecondary)
        } else {
            VStack(spacing: 0) {
                ForEach(outing.dateCandidates) { dateCand in
                    dateRow(outing: outing, candidate: dateCand)
                    if dateCand.id != outing.dateCandidates.last?.id {
                        Divider().padding(.leading, DS.sp4)
                    }
                }
            }
            .background(DS.surface, in: RoundedRectangle(cornerRadius: DS.rCard, style: .continuous))
        }
        Button {
            app.updateOuting(outing.id) { o in
                let label = MockData.extraDateLabels[o.dateCandidates.count % MockData.extraDateLabels.count]
                o.dateCandidates.append(DateCandidate(id: UUID().uuidString, label: label, otherVotes: 0, myVote: false))
            }
        } label: {
            Label("日程候補を追加", systemImage: "plus")
                .frame(maxWidth: .infinity, minHeight: 34)
        }
        .buttonStyle(.bordered)

        SectionTitle(text: "友達を誘う（任意）")
        Button {
            showInvite = true
        } label: {
            Label("招待URLを共有", systemImage: "link")
                .frame(maxWidth: .infinity, minHeight: 34)
        }
        .buttonStyle(.bordered)
        .sheet(isPresented: $showInvite) {
            InviteSheet(outingID: outing.id)
                .presentationDetents([.height(340)])
        }

        if outing.isOwnedByMe {
            SectionTitle(text: "お出かけを始める")
            Button {
                showActivateConfirm = true
            } label: {
                Label("写真共有を始める（おでかけ中へ）", systemImage: "camera.fill")
                    .font(.body.weight(.bold))
                    .frame(maxWidth: .infinity, minHeight: 40)
            }
            .buttonStyle(.borderedProminent)
            // OPEN-STATE-001: ACTIVE移行はOWNERの明示操作（技術仕様の解釈を採用）
            .confirmationDialog("写真共有を始めますか？\nメンバーは非公開アルバムへ写真を追加できるようになります。候補・投票は締め切られます。",
                                isPresented: $showActivateConfirm, titleVisibility: .visible) {
                Button("始める") {
                    if outing.selectedSpotID == nil {
                        app.toast("行く場所を1件以上決めてください")
                    } else {
                        app.updateOuting(outing.id) { $0.state = .active }
                    }
                }
                Button("まだ", role: .cancel) {}
            }

            Text("日程が未定でも始められます。開始後は写真の追加・閲覧・端末保存ができるようになります。")
                .font(.caption2)
                .foregroundStyle(DS.textSecondary)

            Button("このお出かけを中止する", role: .destructive) {
                showCancelConfirm = true
            }
            .font(.footnote)
            .frame(maxWidth: .infinity)
            .confirmationDialog("お出かけを中止しますか？\n招待・候補・投票・写真追加が停止されます。この操作は取り消せません。",
                                isPresented: $showCancelConfirm, titleVisibility: .visible) {
                Button("中止する", role: .destructive) {
                    app.updateOuting(outing.id) { $0.state = .canceled }
                }
                Button("やめる", role: .cancel) {}
            }
        }
    }

    private func candidateRow(outing: Outing, candidate: SpotCandidate) -> some View {
        let spot = app.spot(candidate.spotID)
        return HStack(spacing: DS.sp3) {
            PhotoPlaceholder(colors: spot.colors, emoji: spot.emoji, emojiSize: 20)
                .frame(width: 46, height: 46)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(spot.name).font(.footnote.weight(.bold)).lineLimit(1)
                    if candidate.isSelected {
                        Text("行く場所")
                            .font(.caption2.weight(.heavy))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(DS.accent, in: Capsule())
                    }
                }
                Text("\(spot.area)・追加: \(candidate.addedBy)")
                    .font(.caption2)
                    .foregroundStyle(DS.textSecondary)
            }
            Spacer()
            if outing.isOwnedByMe && !candidate.isSelected {
                Button("決める") {
                    // 同票の自動決定はしない（CAND-003）
                    app.updateOuting(outing.id) { o in
                        for i in o.candidates.indices {
                            o.candidates[i].isSelected = (o.candidates[i].id == candidate.id)
                        }
                    }
                    app.toast("行く場所を決めました（投票結果は参考にします）")
                }
                .font(.caption.weight(.bold))
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
            Button {
                // 「行きたい」1ユーザー1候補1票（VOTE-001）
                app.updateOuting(outing.id) { o in
                    if let i = o.candidates.firstIndex(where: { $0.id == candidate.id }) {
                        o.candidates[i].myVote.toggle()
                    }
                }
            } label: {
                VStack(spacing: 1) {
                    Text("🙋 \(candidate.voteCount)").font(.footnote.weight(.bold))
                    Text("行きたい").font(.caption2)
                }
                .frame(width: 56)
                .padding(.vertical, 5)
                .background(candidate.myVote ? DS.accent.opacity(0.12) : .clear,
                            in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(candidate.myVote ? DS.accent : DS.line, lineWidth: 1.5)
                )
                .foregroundStyle(candidate.myVote ? DS.accent : DS.textSecondary)
            }
            .buttonStyle(.plain)
        }
        .padding(DS.sp3)
    }

    private func dateRow(outing: Outing, candidate: DateCandidate) -> some View {
        HStack(spacing: DS.sp3) {
            VStack(alignment: .leading, spacing: 2) {
                Text("📅 \(candidate.label)").font(.footnote.weight(.bold))
                Text("行ける人 \(candidate.voteCount)人")
                    .font(.caption2)
                    .foregroundStyle(DS.textSecondary)
            }
            Spacer()
            if outing.isOwnedByMe {
                Button("この日に決める") {
                    // 日程確定は任意（DATE-003）
                    app.updateOuting(outing.id) { $0.dateLabel = candidate.label }
                    app.toast("日程を確定しました")
                }
                .font(.caption.weight(.bold))
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
            Button {
                // 「行ける」1ユーザー1候補1票（DATE-002）
                app.updateOuting(outing.id) { o in
                    if let i = o.dateCandidates.firstIndex(where: { $0.id == candidate.id }) {
                        o.dateCandidates[i].myVote.toggle()
                    }
                }
            } label: {
                VStack(spacing: 1) {
                    Text("✋ \(candidate.voteCount)").font(.footnote.weight(.bold))
                    Text("行ける").font(.caption2)
                }
                .frame(width: 56)
                .padding(.vertical, 5)
                .background(candidate.myVote ? DS.accent.opacity(0.12) : .clear,
                            in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(candidate.myVote ? DS.accent : DS.line, lineWidth: 1.5)
                )
                .foregroundStyle(candidate.myVote ? DS.accent : DS.textSecondary)
            }
            .buttonStyle(.plain)
        }
        .padding(DS.sp3)
    }

    // MARK: ACTIVE（PHOTO-007〜009）

    @ViewBuilder
    private func activeBody(_ outing: Outing) -> some View {
        if let spotID = outing.selectedSpotID {
            let spot = app.spot(spotID)
            SectionTitle(text: "行く場所")
            NavigationLink {
                SpotDetailView(spotID: spot.id)
            } label: {
                SpotRow(spot: spot)
            }
            .buttonStyle(.plain)

            HStack(spacing: DS.sp3) {
                Button {
                    app.openMap(.aroundSpot(spot.id))
                } label: {
                    Label("周辺を探索", systemImage: "mappin.and.ellipse")
                        .font(.footnote.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 32)
                }
                .buttonStyle(.bordered)
                Button {
                    app.toast("外部地図アプリへ引き渡します（モック）")
                } label: {
                    Label("行き方", systemImage: "arrow.triangle.turn.up.right.diamond")
                        .font(.footnote.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 32)
                }
                .buttonStyle(.bordered)
            }
        }

        SectionTitle(text: "みんなの写真(非公開アルバム)")
        Text("写真はメンバーだけに表示されます。EXIF・位置情報は取り込み時に削除されます。")
            .font(.caption2)
            .foregroundStyle(DS.textSecondary)
        albumGrid(outing, canAdd: true)

        if outing.isOwnedByMe {
            Button {
                showEndConfirm = true
            } label: {
                Label("お出かけを終了する(ふりかえりへ)", systemImage: "flag.checkered")
                    .font(.body.weight(.bold))
                    .frame(maxWidth: .infinity, minHeight: 40)
            }
            .buttonStyle(.borderedProminent)
            .padding(.top, DS.sp3)
            .confirmationDialog("お出かけを終了しますか？\n終了から10日間はふりかえり期間として、写真の追加・閲覧・端末保存と投稿作成ができます。",
                                isPresented: $showEndConfirm, titleVisibility: .visible) {
                Button("終了する") {
                    // REVIEWING開始時に期限を固定（STATE-003）
                    app.updateOuting(outing.id) { o in
                        o.state = .reviewing
                        o.daysLeft = 10
                    }
                }
                Button("まだ続ける", role: .cancel) {}
            }
        }
    }

    // MARK: REVIEWING（ARCH-001〜007）

    @ViewBuilder
    private func reviewingBody(_ outing: Outing) -> some View {
        HStack(spacing: DS.sp4) {
            Text("\(outing.daysLeft)")
                .font(.system(size: 36, weight: .black))
                .foregroundStyle(Color(hex: 0xA8720F))
            VStack(alignment: .leading, spacing: 2) {
                Text("日後にふりかえり期間が終わります")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(DS.warnText)
                Text("それまでは写真の追加・閲覧・端末保存ができます。自分のカメラロールの写真は期間後も無料で見返せます。")
                    .font(.caption2)
                    .foregroundStyle(DS.warnText)
            }
        }
        .padding(DS.sp4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(DS.warnBG, in: RoundedRectangle(cornerRadius: DS.rCard, style: .continuous))

        SectionTitle(text: "共有アルバム")
        albumGrid(outing, canAdd: true)

        // 有料保存の提案（ARCH-003: 1人の購入で全員閲覧）
        VStack(alignment: .leading, spacing: DS.sp2) {
            Text("💎 共有アルバムをずっと残す")
                .font(.subheadline.weight(.heavy))
            Text("友達の未保存写真を含むアルバム全体をサーバーに残せます。誰か1人の購入でメンバー全員が期間後も閲覧できます(閲覧専用)。")
                .font(.caption)
                .foregroundStyle(DS.textSecondary)
                .lineSpacing(3)
            if outing.isPaidArchive {
                Label("このアルバムは保存済みです(全員が期間後も閲覧できます)", systemImage: "checkmark.seal.fill")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(DS.success)
            } else {
                Button {
                    showPurchase = true
                } label: {
                    Text("アルバム保存を購入(モック)")
                        .font(.subheadline.weight(.bold))
                        .frame(maxWidth: .infinity, minHeight: 34)
                }
                .buttonStyle(.borderedProminent)
                .confirmationDialog("共有アルバムの保存\n・閲覧できる人: ふりかえり開始時点の参加メンバー全員\n・保存後は閲覧専用\n・返金・取消時は閲覧権限が再評価されます",
                                    isPresented: $showPurchase, titleVisibility: .visible) {
                    Button("購入する ¥---(価格は基本設計で確定)") {
                        app.updateOuting(outing.id) { $0.isPaidArchive = true }
                        app.toast("購入が完了しました(サーバーで権限を確認済み)")
                    }
                    Button("購入を復元") { app.toast("購入を復元しました(モック)") }
                    Button("キャンセル", role: .cancel) {}
                }
            }
        }
        .padding(DS.sp4)
        .background(
            LinearGradient(colors: [Color(hex: 0xEAF4F1), Color(hex: 0xDCEEE8)],
                           startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: DS.rCard, style: .continuous))

        // デモ専用: 期限到達のシミュレート（実装ではサーバーの期限ジョブ）
        VStack(alignment: .leading, spacing: DS.sp2) {
            Text("🧪 デモ操作").font(.caption.weight(.heavy))
            Button("10日経過をシミュレート(ARCHIVEDへ)") {
                let paid = outing.isPaidArchive
                app.updateOuting(outing.id) { $0.state = .archived }
                app.toast(paid ? "期限到達: 有料保存済みのため閲覧は継続されます"
                               : "期限到達: 未保存の共有写真は24時間以内に削除されます")
            }
            .font(.caption.weight(.bold))
        }
        .padding(DS.sp3)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(hex: 0xF6F2FC), in: RoundedRectangle(cornerRadius: DS.rCard, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: DS.rCard, style: .continuous)
                .stroke(Color(hex: 0xB7A6DC), style: StrokeStyle(lineWidth: 1.5, dash: [5]))
        )
        .foregroundStyle(Color(hex: 0x5B4692))
    }

    // MARK: ARCHIVED（ARCH-004〜005）

    @ViewBuilder
    private func archivedBody(_ outing: Outing) -> some View {
        if outing.isPaidArchive {
            NoticeCard(text: "💎 保存済みアルバム(閲覧専用)。写真の追加・新規端末保存・招待はできません。自分の写真の削除・通報は引き続き行えます。")
            albumGrid(outing, canAdd: false)
            Button {
                app.startPublish(seed: PublishSeed(photos: [outing.photos.first ?? "📷"], spotID: outing.selectedSpotID))
            } label: {
                Label("自分の写真からスポットを投稿", systemImage: "megaphone")
                    .frame(maxWidth: .infinity, minHeight: 34)
            }
            .buttonStyle(.bordered)
        } else {
            StateCanvasView(
                art: "🌙",
                title: "共有アルバムは終了しました",
                message: "ふりかえり期間が終わったため、サーバー上の共有写真は削除されました。\nあなたのカメラロールに残っている写真と、期間中に端末保存した写真は端末内アルバムとして見返せます。",
                actionTitle: "端末内の思い出を見る"
            ) {
                app.toast("端末内の写真を表示します(モック)")
            }
        }
    }

    // MARK: 共有アルバムグリッド

    private func albumGrid(_ outing: Outing, canAdd: Bool) -> some View {
        let palettes: [[UInt32]] = [[0xF7B267, 0xE86A33], [0x8FCB81, 0x3E8E4E], [0x8EC5E8, 0x3D7AB5],
                                    [0xF2A7C3, 0xC75B8B], [0xC9A227, 0x8C6A1D], [0xB08968, 0x6F4E37],
                                    [0xD8B4E2, 0x8E5BA6], [0x7FD1E8, 0x2A8FBD]]
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 3), spacing: 4) {
            ForEach(Array(outing.photos.enumerated()), id: \.offset) { index, emoji in
                Button {
                    photoAction = PhotoActionTarget(index: index)
                } label: {
                    PhotoPlaceholder(colors: palettes[index % palettes.count].map { Color(hex: $0) },
                                     emoji: emoji, emojiSize: 28)
                        .aspectRatio(1, contentMode: .fit)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
            }
            if canAdd {
                Button {
                    showPhotoPicker = true
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "plus").font(.title3.weight(.bold)).foregroundStyle(DS.accent)
                        Text("写真を追加").font(.caption2.weight(.bold)).foregroundStyle(DS.textSecondary)
                    }
                    .frame(maxWidth: .infinity)
                    .aspectRatio(1, contentMode: .fit)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(DS.line, style: StrokeStyle(lineWidth: 2, dash: [6]))
                    )
                }
                .buttonStyle(.plain)
            }
        }
        // 写真ピッカーのモック（実装ではSystem Photo Picker: PHOTO仕様）
        .confirmationDialog("写真を追加\nシステム写真ピッカーで選びます(写真ライブラリ全体の権限は求めません)。1回20枚まで。",
                            isPresented: $showPhotoPicker, titleVisibility: .visible) {
            Button("3枚を追加(モック)") {
                app.updateOuting(outingID) { o in
                    guard o.photos.count <= 97 else { return }
                    for _ in 0..<3 {
                        o.photos.append(MockData.extraPhotos[o.photos.count % MockData.extraPhotos.count])
                    }
                }
                app.toast("アップロード完了(EXIF/GPSは端末内で除去済み)")
            }
            Button("キャンセル", role: .cancel) {}
        }
        // 写真アクション（PHOTO-007〜009: 端末保存・非表示・通報・本人削除）
        .confirmationDialog("写真", isPresented: Binding(
            get: { photoAction != nil },
            set: { if !$0 { photoAction = nil } }
        ), titleVisibility: .visible) {
            if let target = photoAction, let outing = app.outing(outingID) {
                if outing.state == .active || outing.state == .reviewing {
                    Button("端末に保存") { app.toast("端末に保存しました(期間中のみ・明示操作)") }
                }
                Button("この写真からスポットを投稿") {
                    let emoji = outing.photos.indices.contains(target.index) ? outing.photos[target.index] : "📷"
                    app.startPublish(seed: PublishSeed(photos: [emoji], spotID: outing.selectedSpotID))
                }
                Button("非表示にする") { app.toast("自分の画面で非表示にしました") }
                Button("通報する") { app.toast("通報を受け付けました") }
                Button("削除する(自分の写真のみ)", role: .destructive) {
                    app.updateOuting(outingID) { o in
                        if o.photos.indices.contains(target.index) {
                            o.photos.remove(at: target.index)
                        }
                    }
                    app.toast("削除を受け付けました(原本・サムネイルを24時間以内に削除)")
                }
                Button("キャンセル", role: .cancel) {}
            }
        }
    }
}

// MARK: - 招待シート（INV-001〜003）

struct InviteSheet: View {
    @EnvironmentObject var app: AppState
    @Environment(\.dismiss) private var dismiss
    let outingID: String

    var body: some View {
        VStack(alignment: .leading, spacing: DS.sp3) {
            Text("招待URLを共有")
                .font(.title3.weight(.bold))
                .padding(.top, DS.sp4)
            Text("URLの有効期限は7日間。いつでも失効・再発行できます。参加できるのは既存の友達を想定しています。")
                .font(.footnote)
                .foregroundStyle(DS.textSecondary)
                .lineSpacing(3)
            Text("https://spot.example/i/Xk2…(モック)")
                .font(.caption.monospaced())
                .padding(DS.sp3)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(DS.noticeBG, in: RoundedRectangle(cornerRadius: DS.rControl, style: .continuous))

            Button {
                // 参加上限20人（OUT-003）
                app.updateOuting(outingID) { o in
                    guard o.members.count < 20 else { return }
                    let name = MockData.friendNames[o.members.count % MockData.friendNames.count]
                    o.members.append(OutingMember(name: name))
                }
                if let outing = app.outing(outingID), let last = outing.members.last {
                    app.toast("\(last.name)さんが参加しました")
                }
                dismiss()
            } label: {
                Label("共有シートを開く(モック: 友達が参加)", systemImage: "square.and.arrow.up")
                    .frame(maxWidth: .infinity, minHeight: 36)
            }
            .buttonStyle(.borderedProminent)

            Button {
                app.toast("招待URLを失効しました。新しいURLを発行できます")
                dismiss()
            } label: {
                Label("URLを失効する", systemImage: "trash")
                    .frame(maxWidth: .infinity, minHeight: 36)
            }
            .buttonStyle(.bordered)

            Button("閉じる") { dismiss() }
                .foregroundStyle(DS.textSecondary)
                .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, DS.sp5)
        .presentationDragIndicator(.visible)
    }
}

// MARK: - 候補追加シート（CAND-001: 同一スポットは1候補まで）

struct AddCandidateSheet: View {
    @EnvironmentObject var app: AppState
    @Environment(\.dismiss) private var dismiss
    let outingID: String

    var body: some View {
        let outing = app.outing(outingID)
        let existing = Set(outing?.candidates.map(\.spotID) ?? [])
        let available = app.bookmarks.filter { !existing.contains($0.spotID) }

        NavigationStack {
            Group {
                if available.isEmpty {
                    StateCanvasView(art: "🔖", title: "追加できる保存スポットがありません",
                                    message: "同じお出かけに同じスポットは1候補までです")
                } else {
                    ScrollView {
                        LazyVStack(spacing: DS.sp2) {
                            ForEach(available) { bookmark in
                                let spot = app.spot(bookmark.spotID)
                                Button {
                                    app.updateOuting(outingID) { o in
                                        o.candidates.append(SpotCandidate(
                                            id: UUID().uuidString, spotID: spot.id, addedBy: "あなた",
                                            otherVotes: 0, myVote: false, isSelected: false))
                                    }
                                    app.toast("候補に追加しました")
                                    dismiss()
                                } label: {
                                    SpotRow(spot: spot)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(DS.sp4)
                    }
                }
            }
            .background(DS.canvas)
            .navigationTitle("保存から候補を追加")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
