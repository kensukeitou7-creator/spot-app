import SwiftUI

// MARK: - ログイン要求シート（AUTH-001: 閲覧は継続可能と明示）

struct LoginPromptSheet: View {
    @EnvironmentObject var app: AppState
    @Environment(\.dismiss) private var dismiss
    let prompt: LoginPrompt

    var body: some View {
        VStack(spacing: DS.sp4) {
            Text("ログインが必要です")
                .font(.title3.weight(.bold))
                .padding(.top, DS.sp5)
            Text("\(prompt.label)にはログインが必要です。\n閲覧はログインなしで続けられます。")
                .font(.footnote)
                .foregroundStyle(DS.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(4)

            Button {
                app.mockSignInWithApple()
            } label: {
                Label("Appleでサインイン", systemImage: "applelogo")
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: 40)
            }
            .buttonStyle(.borderedProminent)
            .tint(.black)

            Button("あとで") {
                app.cancelAuth()
                dismiss()
            }
            .foregroundStyle(DS.textSecondary)
        }
        .padding(.horizontal, DS.sp5)
        .presentationDragIndicator(.visible)
    }
}

// MARK: - 年齢確認・規約同意（AUTH-003: 版と同意日時を保存する想定）

struct ConsentView: View {
    @EnvironmentObject var app: AppState
    @State private var agreed = false

    var body: some View {
        VStack(spacing: DS.sp4) {
            Spacer()
            Text("🗻").font(.system(size: 56))
            Text("ようこそ")
                .font(.title.weight(.black))
            Text("スポット（仮称）は18歳以上の方がご利用いただけます。\nご利用には以下への同意が必要です。")
                .font(.footnote)
                .foregroundStyle(DS.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(5)

            VStack(spacing: 0) {
                consentRow("利用規約", icon: "doc.text")
                Divider()
                consentRow("プライバシーポリシー", icon: "lock")
                Divider()
                consentRow("コミュニティガイドライン", icon: "hand.raised")
            }
            .background(DS.surface, in: RoundedRectangle(cornerRadius: DS.rCard, style: .continuous))

            Toggle(isOn: $agreed) {
                Text("私は18歳以上で、上記すべてに同意します")
                    .font(.footnote)
            }
            .toggleStyle(SwitchToggleStyle(tint: DS.accent))
            .padding(.horizontal, DS.sp1)

            Button {
                app.agreeConsent()
            } label: {
                Text("同意して続ける")
                    .font(.body.weight(.bold))
                    .frame(maxWidth: .infinity, minHeight: 40)
            }
            .buttonStyle(.borderedProminent)
            .disabled(!agreed)

            Button("同意しない（閲覧のみ続ける）") {
                app.cancelAuth()
            }
            .font(.footnote)
            .foregroundStyle(DS.textSecondary)
            Spacer()
        }
        .padding(.horizontal, DS.sp5)
        .background(DS.canvas)
    }

    private func consentRow(_ title: String, icon: String) -> some View {
        Button {
            app.toast("\(title)を表示します（モック）")
        } label: {
            HStack {
                Image(systemName: icon).frame(width: 24)
                Text(title).font(.subheadline)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .padding(DS.sp4)
        }
        .foregroundStyle(DS.textPrimary)
    }
}

// MARK: - ニックネーム設定（PROF-001: 2〜20文字 / PROF-002: 変更は7日に1回）

struct NicknameView: View {
    @EnvironmentObject var app: AppState
    @State private var name = ""

    private var isValid: Bool {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        return trimmed.count >= 2 && trimmed.count <= 20
    }

    var body: some View {
        VStack(spacing: DS.sp4) {
            Spacer()
            Text("🏷️").font(.system(size: 56))
            Text("ニックネームを決めよう")
                .font(.title2.weight(.black))
            Text("公開投稿に表示される名前です（2〜20文字）。\nあとから変更できます（7日間に1回まで）。")
                .font(.footnote)
                .foregroundStyle(DS.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(5)

            TextField("例: たびのすけ", text: $name)
                .textFieldStyle(.plain)
                .multilineTextAlignment(.center)
                .font(.title3)
                .padding(DS.sp4)
                .background(DS.surface, in: RoundedRectangle(cornerRadius: DS.rControl, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: DS.rControl, style: .continuous)
                        .stroke(DS.line, lineWidth: 1.5)
                )

            Button {
                app.finishAuth(nickname: name.trimmingCharacters(in: .whitespaces))
            } label: {
                Text("はじめる")
                    .font(.body.weight(.bold))
                    .frame(maxWidth: .infinity, minHeight: 40)
            }
            .buttonStyle(.borderedProminent)
            .disabled(!isValid)
            Spacer()
        }
        .padding(.horizontal, DS.sp5)
        .background(DS.canvas)
    }
}
