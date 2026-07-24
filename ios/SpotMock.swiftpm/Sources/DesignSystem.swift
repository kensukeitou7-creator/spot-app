import SwiftUI

// デザイントークン（技術仕様 §4.1 / §4.2）
// Feature側で色・角丸・時間を直書きせず、この集合だけを使う（UX-AC-012 のモック表現）

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0
        )
    }
}

enum DS {
    // Semantic color
    static let canvas = Color(hex: 0xF6F7F9)
    static let surface = Color.white
    static let textPrimary = Color(hex: 0x151A21)
    static let textSecondary = Color(hex: 0x5B6673)
    static let accent = Color(hex: 0x1B7A6D)
    static let saved = Color(hex: 0xE86A33)
    static let danger = Color(hex: 0xD64545)
    static let success = Color(hex: 0x2E9E5B)
    static let line = Color(hex: 0xE4E8ED)
    static let noticeBG = Color(hex: 0xF0F4F8)
    static let warnBG = Color(hex: 0xFCF1DE)
    static let warnText = Color(hex: 0x7A5A18)

    // Radius: 12 / 18 / 24 / pill
    static let rControl: CGFloat = 12
    static let rCard: CGFloat = 18
    static let rMedia: CGFloat = 24

    // Spacing: 4 / 8 / 12 / 16 / 24 / 32 / 48
    static let sp1: CGFloat = 4
    static let sp2: CGFloat = 8
    static let sp3: CGFloat = 12
    static let sp4: CGFloat = 16
    static let sp5: CGFloat = 24
    static let sp6: CGFloat = 32
}

// MARK: - 写真プレースホルダー（権利確認済み素材の代替。実装ではPublicPostMedia）

struct PhotoPlaceholder: View {
    let colors: [Color]
    let emoji: String
    var emojiSize: CGFloat = 56
    var showScrim: Bool = false

    var body: some View {
        ZStack {
            LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
            Text(emoji)
                .font(.system(size: emojiSize * 1.9))
                .opacity(0.16)
                .rotationEffect(.degrees(-12))
                .offset(x: -60, y: -60)
            Text(emoji)
                .font(.system(size: emojiSize))
                .shadow(color: .black.opacity(0.25), radius: 8, y: 4)
            if showScrim {
                LinearGradient(colors: [.clear, .black.opacity(0.62)],
                               startPoint: .center, endPoint: .bottom)
            }
        }
        .clipped()
    }
}

// MARK: - バッジ

struct StatusBadge: View {
    let text: String
    let tint: Color
    let background: Color

    var body: some View {
        Text(text)
            .font(.caption2.weight(.bold))
            .padding(.horizontal, 9)
            .padding(.vertical, 3)
            .background(background, in: Capsule())
            .foregroundStyle(tint)
    }
}

// MARK: - 空・案内状態（UI-001 / StateCanvas）

struct StateCanvasView: View {
    let art: String
    let title: String
    let message: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: DS.sp3) {
            Text(art).font(.system(size: 52))
            Text(title).font(.headline.weight(.bold))
            Text(message)
                .font(.footnote)
                .foregroundStyle(DS.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .buttonStyle(.borderedProminent)
                    .tint(DS.accent)
                    .padding(.top, DS.sp2)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, DS.sp6)
        .padding(.vertical, 48)
    }
}

// MARK: - スポット行

struct SpotRow: View {
    let spot: Spot
    var subtitle: String? = nil

    var body: some View {
        HStack(spacing: DS.sp3) {
            PhotoPlaceholder(colors: spot.colors, emoji: spot.emoji, emojiSize: 26)
                .frame(width: 60, height: 60)
                .clipShape(RoundedRectangle(cornerRadius: DS.rControl, style: .continuous))
            VStack(alignment: .leading, spacing: 3) {
                Text(spot.name).font(.subheadline.weight(.bold)).lineLimit(1)
                Text(subtitle ?? "\(spot.area)・\(spot.category)")
                    .font(.caption)
                    .foregroundStyle(DS.textSecondary)
                    .lineLimit(2)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(DS.sp3)
        .background(DS.surface, in: RoundedRectangle(cornerRadius: DS.rCard, style: .continuous))
    }
}

// MARK: - 注意書きカード

struct NoticeCard: View {
    let text: String
    var isWarning: Bool = false

    var body: some View {
        Text(text)
            .font(.caption)
            .lineSpacing(3)
            .foregroundStyle(isWarning ? DS.warnText : DS.textSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(DS.sp3)
            .background(isWarning ? DS.warnBG : DS.noticeBG,
                        in: RoundedRectangle(cornerRadius: DS.rCard, style: .continuous))
    }
}

// MARK: - セクション見出し

struct SectionTitle: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.subheadline.weight(.bold))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, DS.sp4)
    }
}
