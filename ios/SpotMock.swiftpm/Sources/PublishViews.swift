import SwiftUI

// MARK: - 公開投稿フロー（POST-001〜006 / 技術仕様 §10.4）
// 写真選択 → スポット・コメント → 公開前確認 → PENDING_MODERATION

struct PublishFlowView: View {
    @EnvironmentObject var app: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var photos: [String]
    @State private var spotID: String?
    @State private var caption = ""
    @State private var step: Int
    @State private var confirmedRights = false
    @State private var confirmedPrivacy = false
    @State private var showSpotPicker = false

    init(seed: PublishSeed) {
        _photos = State(initialValue: seed.photos)
        _spotID = State(initialValue: seed.spotID)
        // お出かけ写真起点なら写真選択をスキップ
        _step = State(initialValue: seed.photos.isEmpty ? 0 : 1)
    }

    var body: some View {
        Group {
            switch step {
            case 0: pickStep
            case 1: formStep
            default: confirmStep
            }
        }
        .background(DS.canvas)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button(step == 0 || photos.isEmpty ? "キャンセル" : "戻る") {
                    if step > 0 && !photos.isEmpty {
                        step -= 1
                    } else {
                        dismiss()
                    }
                }
            }
        }
    }

    // MARK: Step 0: 写真選択（PHOTO: System Photo Picker想定 / 1〜3枚）

    private var pickStep: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DS.sp4) {
                NoticeCard(text: "カメラロールから1〜3枚選べます。選んだ写真だけがアップロードされます（写真ライブラリ全体の権限は求めません）")

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 3), spacing: 4) {
                    ForEach(MockData.cameraRoll, id: \.self) { emoji in
                        let selectedIndex = photos.firstIndex(of: emoji)
                        Button {
                            if let idx = selectedIndex {
                                photos.remove(at: idx)
                            } else if photos.count >= 3 {
                                app.toast("写真は3枚まで選べます")
                            } else {
                                photos.append(emoji)
                            }
                        } label: {
                            PhotoPlaceholder(colors: [Color(hex: 0xC9D4E2), Color(hex: 0x8B9BB4)],
                                             emoji: emoji, emojiSize: 30)
                                .aspectRatio(1, contentMode: .fit)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                .overlay(alignment: .topTrailing) {
                                    ZStack {
                                        Circle()
                                            .fill(selectedIndex != nil ? DS.accent : .white.opacity(0.8))
                                            .frame(width: 24, height: 24)
                                            .overlay(Circle().stroke(.white, lineWidth: 1.5))
                                        if let idx = selectedIndex {
                                            Text("\(idx + 1)")
                                                .font(.caption.weight(.heavy))
                                                .foregroundStyle(.white)
                                        }
                                    }
                                    .padding(6)
                                }
                                .overlay {
                                    if selectedIndex != nil {
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .stroke(DS.accent, lineWidth: 3)
                                    }
                                }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(DS.sp4)
        }
        .navigationTitle("写真を選ぶ")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("次へ") { step = 1 }
                    .font(.body.weight(.bold))
                    .disabled(photos.isEmpty)
            }
        }
    }

    // MARK: Step 1: スポット必須 + コメント（POST-001 / POST-003）

    private var formStep: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DS.sp4) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: DS.sp2) {
                        ForEach(photos, id: \.self) { emoji in
                            PhotoPlaceholder(colors: [Color(hex: 0xC9D4E2), Color(hex: 0x8B9BB4)],
                                             emoji: emoji, emojiSize: 34)
                                .frame(width: 108, height: 135)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                    }
                }

                SectionTitle(text: "スポット（必須）")
                if let id = spotID {
                    Button {
                        showSpotPicker = true
                    } label: {
                        SpotRow(spot: app.spot(id), subtitle: "\(app.spot(id).area)・タップで変更")
                    }
                    .buttonStyle(.plain)
                } else {
                    Button {
                        showSpotPicker = true
                    } label: {
                        Label("スポットを選ぶ", systemImage: "mappin")
                            .frame(maxWidth: .infinity, minHeight: 36)
                    }
                    .buttonStyle(.bordered)
                }

                SectionTitle(text: "コメント（任意・200文字まで）")
                TextField("おすすめポイント、行った時間帯など", text: $caption, axis: .vertical)
                    .lineLimit(3...5)
                    .padding(DS.sp3)
                    .background(DS.surface, in: RoundedRectangle(cornerRadius: DS.rControl, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: DS.rControl, style: .continuous).stroke(DS.line, lineWidth: 1.5))
                    .onChange(of: caption) { _, newValue in
                        if newValue.count > 200 { caption = String(newValue.prefix(200)) }
                    }

                NoticeCard(text: "公開されるのは 写真・ニックネーム・スポット・コメント だけです。お出かけ名・メンバー・正確な日時・撮影時刻は公開されません。")

                Button {
                    if spotID == nil {
                        app.toast("スポットを選んでください")
                    } else {
                        step = 2
                    }
                } label: {
                    Text("公開前の確認へ")
                        .font(.body.weight(.bold))
                        .frame(maxWidth: .infinity, minHeight: 40)
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(DS.sp4)
        }
        .navigationTitle("投稿を作成")
        .sheet(isPresented: $showSpotPicker) {
            NavigationStack {
                ScrollView {
                    LazyVStack(spacing: DS.sp2) {
                        ForEach(MockData.spots.prefix(8)) { spot in
                            Button {
                                spotID = spot.id
                                showSpotPicker = false
                            } label: {
                                SpotRow(spot: spot)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(DS.sp4)
                }
                .background(DS.canvas)
                .navigationTitle("スポットを選ぶ")
                .navigationBarTitleDisplayMode(.inline)
            }
            .presentationDetents([.medium, .large])
        }
    }

    // MARK: Step 2: 公開前確認（POST-004: 権利・被写体配慮の確認を必須）

    private var confirmStep: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DS.sp4) {
                NoticeCard(text: "全体へ公開されます。公開後の編集はできません（削除して再作成できます）。", isWarning: true)

                VStack(spacing: 0) {
                    confirmRow("写真", "\(photos.joined(separator: " "))（\(photos.count)枚）")
                    Divider().padding(.leading, DS.sp4)
                    confirmRow("スポット", spotID.map { "\(app.spot($0).name)（\(app.spot($0).area)）" } ?? "—")
                    Divider().padding(.leading, DS.sp4)
                    confirmRow("投稿者", "@\(app.nickname ?? "")")
                    Divider().padding(.leading, DS.sp4)
                    confirmRow("コメント", caption.isEmpty ? "—" : caption)
                }
                .background(DS.surface, in: RoundedRectangle(cornerRadius: DS.rCard, style: .continuous))

                Toggle(isOn: $confirmedRights) {
                    Text("写真の権利は自分にあり、他人の顔など被写体への配慮を確認しました")
                        .font(.footnote)
                }
                .toggleStyle(SwitchToggleStyle(tint: DS.accent))

                Toggle(isOn: $confirmedPrivacy) {
                    Text("個人情報（自宅・車のナンバー等）が写り込んでいないことを確認しました")
                        .font(.footnote)
                }
                .toggleStyle(SwitchToggleStyle(tint: DS.accent))

                Button {
                    guard let spotID else { return }
                    app.submitPost(spotID: spotID, photos: photos, caption: caption)
                    dismiss()
                } label: {
                    Text("公開を申請する")
                        .font(.body.weight(.bold))
                        .frame(maxWidth: .infinity, minHeight: 40)
                }
                .buttonStyle(.borderedProminent)
                .disabled(!confirmedRights || !confirmedPrivacy)

                Text("安全確認を通過した後に公開されます（確認中 → 公開）")
                    .font(.caption2)
                    .foregroundStyle(DS.textSecondary)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
            }
            .padding(DS.sp4)
        }
        .navigationTitle("公開前の確認")
    }

    private func confirmRow(_ key: String, _ value: String) -> some View {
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
}
