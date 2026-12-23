import SwiftUI

enum SettingsPage: String, CaseIterable, Identifiable {
    case about = "关于我们"
    case terms = "用户协议"
    case privacy = "隐私协议"
    case help = "使用帮助"
    case feedback = "反馈和建议"

    var id: Self { self }

    var icon: String {
        switch self {
        case .about: "ico_tab_adventure"
        case .terms: "ico_scroll"
        case .privacy: "item-ward"
        case .help: "ico_formation"
        case .feedback: "ico_bag"
        }
    }

    var summary: String {
        switch self {
        case .about: "版本、游戏特色和美术说明"
        case .terms: "游戏使用、铜钱与本地存档"
        case .privacy: "设备上的数据以及如何清除"
        case .help: "布阵、关卡解锁与军务委托"
        case .feedback: "本地草稿、复制与分享"
        }
    }
}

struct SettingsView: View {
    let store: GameStore
    @Environment(\.dismiss) private var dismiss
    @State private var soundOn = GameAudio.shared.soundEnabled
    @State private var hapticsOn = GameAudio.shared.hapticsEnabled

    var body: some View {
        NavigationStack {
            SettingsContent(title: "游戏设置") {
                VStack(spacing: 8) {
                    ForEach(SettingsPage.allCases) { page in
                        NavigationLink(value: page) {
                            HStack(alignment: .center, spacing: 12) {
                                Image(page.icon)
                                    .resizable().scaledToFit()
                                    .frame(width: 35, height: 35)
                                    .accessibilityHidden(true)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(page.rawValue)
                                        .font(.system(.headline, design: .serif, weight: .bold))
                                        .foregroundStyle(Ink.inkDark)
                                    Text(page.summary)
                                        .font(.footnote)
                                        .foregroundStyle(Ink.inkSub)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                Image(systemName: "chevron.right")
                                    .font(.caption.bold())
                                    .foregroundStyle(Ink.inkSub)
                                    .accessibilityHidden(true)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .frame(minHeight: 58)
                            .gameCard(.cardParchment)
                            .accessibilityElement(children: .combine)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("setting-\(page)")
                    }
                }

                SettingsCard(title: "战场偏好", icon: "item-drum") {
                    Toggle("战鼓与音效", isOn: $soundOn)
                        .onChange(of: soundOn) { _, value in
                            GameAudio.shared.soundEnabled = value
                            if value { GameAudio.shared.play(.coin) }
                        }
                    Divider()
                    Toggle("触觉反馈", isOn: $hapticsOn)
                        .onChange(of: hapticsOn) { _, value in
                            GameAudio.shared.hapticsEnabled = value
                            if value { GameAudio.shared.play(.tap) }
                        }
                }
                .tint(Ink.vermilion)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") { dismiss() }
                        .tint(Ink.gold)
                }
                .hideSharedBackgroundIfAvailable()
            }
            .navigationDestination(for: SettingsPage.self) { page in
                switch page {
                case .about: AboutView()
                case .terms: UserAgreementView()
                case .privacy: PrivacyPolicyView()
                case .help: HelpView(store: store)
                case .feedback: FeedbackView()
                }
            }
        }
    }
}
