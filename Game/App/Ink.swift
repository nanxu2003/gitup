import SwiftUI
import UIKit

// MARK: - L4 Unified Dark Crimson-Bronze Obsidian & Imperial Gold Design Tokens

enum Ink {
    // Deep carved obsidian-bronze & burnished imperial gold palette (unified with Promo UI)
    static let ground = Color(red: 0.12, green: 0.08, blue: 0.06)            // Deep obsidian mahogany
    static let panel = Color(red: 0.16, green: 0.11, blue: 0.09)             // Dark carved bronze inner panel
    static let inkDark = Color(red: 0.99, green: 0.95, blue: 0.86)           // Radiant ivory primary text (high contrast on dark cards)
    static let inkSub = Color(red: 0.83, green: 0.75, blue: 0.63)            // Warm champagne sand secondary text
    static let gold = Color(red: 0.99, green: 0.82, blue: 0.36)              // Imperial burnished gold
    static let goldDeep = Color(red: 0.96, green: 0.72, blue: 0.24)          // Warm amber gold accent
    static let paper = Color(red: 1.00, green: 0.97, blue: 0.90)             // Bright ivory cream
    static let muted = Color(red: 0.80, green: 0.72, blue: 0.60)             // Soft sand caption
    static let vermilion = Color(red: 1.00, green: 0.45, blue: 0.32)         // Luminous crimson-coral accent (pops on dark cards)
    static let green = Color(red: 0.44, green: 0.88, blue: 0.70)             // Luminous celadon jade (pops on dark cards)
    static let jadeBright = Color(red: 0.46, green: 0.92, blue: 0.74)        // Bright spirit jade
    static let shieldBlue = Color(red: 0.42, green: 0.80, blue: 1.00)        // Spirit shield cyan
    static let line = Color(red: 0.90, green: 0.72, blue: 0.34).opacity(0.28)
}

extension Faction {
    var color: Color {
        switch self {
        case .shu: Color(red: 0.46, green: 0.90, blue: 0.72)
        case .wei: Color(red: 0.56, green: 0.76, blue: 1.00)
        case .wu: Color(red: 1.00, green: 0.54, blue: 0.40)
        case .qun: Color(red: 1.00, green: 0.82, blue: 0.38)
        }
    }

    var brightColor: Color { color }
}

extension Item {
    var flagColor: Color {
        switch self {
        case .jade: Ink.jadeBright
        case .night: Color(red: 0.60, green: 0.76, blue: 1.0)
        case .phoenix: Color(red: 1.0, green: 0.78, blue: 0.28)
        default: Ink.gold
        }
    }
}

// MARK: - L1 / L2 1:1 Extracted 9-Slice Texture System

enum NineSliceKind {
    case cardParchment
    case cardActive
    case cardLocked
    case cardBoss
    case modalScroll
    case logBar
    case ribbonHeader
    case btnPrimary
    case btnSecondary
    case tabActive
    case tabInactive
    case coinPill
    case hpTrack
    case tagVermilion
    case topBar
    case dockBar

    var imageName: String {
        switch self {
        case .cardParchment: "ui_card_boss"
        case .cardActive: "ui_card_boss"
        case .cardLocked: "ui_log_bar"
        case .cardBoss: "ui_card_boss"
        case .modalScroll: "ui_card_boss"
        case .logBar: "ui_log_bar"
        case .ribbonHeader: "ui_ribbon_header"
        case .btnPrimary: "ui_btn_primary"
        case .btnSecondary: "ui_btn_secondary"
        case .tabActive: "ui_tab_active"
        case .tabInactive: "ui_tab_inactive"
        case .coinPill: "ui_coin_pill"
        case .hpTrack: "ui_hp_track"
        case .tagVermilion: "ui_tag_vermilion"
        case .topBar: "ui_top_bar"
        case .dockBar: "ui_dock_bar"
        }
    }

    // Exact measured 9-slice margins scaled for @3x assets
    var capInsets: EdgeInsets {
        switch self {
        case .cardParchment: EdgeInsets(top: 14, leading: 30, bottom: 14, trailing: 30)
        case .cardActive:    EdgeInsets(top: 14, leading: 30, bottom: 14, trailing: 30)
        case .cardLocked:    EdgeInsets(top: 7, leading: 18, bottom: 7, trailing: 18)
        case .cardBoss:      EdgeInsets(top: 14, leading: 30, bottom: 14, trailing: 30)
        case .modalScroll:   EdgeInsets(top: 14, leading: 30, bottom: 14, trailing: 30)
        case .logBar:        EdgeInsets(top: 7, leading: 18, bottom: 7, trailing: 18)
        case .ribbonHeader:  EdgeInsets(top: 14, leading: 68, bottom: 10, trailing: 68)
        case .btnPrimary:    EdgeInsets(top: 12, leading: 18, bottom: 12, trailing: 18)
        case .btnSecondary:  EdgeInsets(top: 11, leading: 16, bottom: 11, trailing: 18)
        case .tabActive:     EdgeInsets(top: 8, leading: 10, bottom: 9, trailing: 10)
        case .tabInactive:   EdgeInsets(top: 10, leading: 14, bottom: 10, trailing: 14)
        case .coinPill:      EdgeInsets(top: 6, leading: 20, bottom: 6, trailing: 10)
        case .hpTrack:       EdgeInsets(top: 7, leading: 12, bottom: 7, trailing: 12)
        case .tagVermilion:  EdgeInsets(top: 6, leading: 9, bottom: 6, trailing: 9)
        case .topBar:        EdgeInsets(top: 2, leading: 16, bottom: 6, trailing: 16)
        case .dockBar:       EdgeInsets(top: 10, leading: 22, bottom: 12, trailing: 22)
        }
    }
}

struct NineSliceBox: View {
    let kind: NineSliceKind

    var body: some View {
        Image(kind.imageName)
            .resizable(capInsets: kind.capInsets, resizingMode: .stretch)
            .interpolation(.high)
            .accessibilityHidden(true)
    }
}

// MARK: - L0 Clean Scene Backdrops

enum GameBackdropKind {
    case map, hall, arena, mountain, royalCity, jadeArena, arenaHall, summonAltar

    var imageName: String {
        switch self {
        case .map: "bg_summon_altar"
        case .hall: "bg_arena_hall"
        case .arena: "bg_jade_arena"
        case .mountain: "JianmenArena"
        case .royalCity: "bg_royal_city_map"
        case .jadeArena: "bg_jade_arena"
        case .arenaHall: "bg_arena_hall"
        case .summonAltar: "bg_summon_altar"
        }
    }
}

struct GameBackdrop: View {
    let kind: GameBackdropKind

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            if size.width.isFinite, size.height.isFinite, size.width > 0, size.height > 0 {
                Image(kind.imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size.width, height: size.height)
                    .clipped()
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

// MARK: - Shared HUD & Chrome Components

extension ToolbarContent {
    @ToolbarContentBuilder
    func hideSharedBackgroundIfAvailable() -> some ToolbarContent {
        if #available(iOS 26.0, *) {
            sharedBackgroundVisibility(.hidden)
        } else {
            self
        }
    }
}

struct CoinPill: View {
    let value: Int

    var body: some View {
        HStack(spacing: 5) {
            Image("ico_coin")
                .resizable()
                .scaledToFit()
                .frame(width: 20, height: 20)
                .accessibilityHidden(true)
            Text(value.formatted())
                .font(.system(.subheadline, design: .rounded, weight: .heavy))
                .monospacedDigit()
                .foregroundStyle(Ink.gold)
                .shadow(color: .black.opacity(0.65), radius: 1, y: 1)
        }
        .padding(.leading, 8)
        .padding(.trailing, 12)
        .padding(.vertical, 5)
        .background { NineSliceBox(kind: .logBar) }
        .fixedSize()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("铜钱 \(value)")
        .accessibilityIdentifier("coin-balance")
    }
}

struct GameNavTitle: ToolbarContent {
    let title: String

    var body: some ToolbarContent {
        ToolbarItem(placement: .principal) {
            Text(title)
                .font(.system(.headline, design: .serif, weight: .black))
                .foregroundStyle(Ink.paper)
                .shadow(color: .black.opacity(0.65), radius: 1, y: 1)
                .padding(.horizontal, 14)
                .padding(.vertical, 5)
                .background { NineSliceBox(kind: .logBar) }
                .accessibilityAddTraits(.isHeader)
        }
        .hideSharedBackgroundIfAvailable()
    }
}

struct WalletToolbar: ToolbarContent {
    let value: Int
    var placement: ToolbarItemPlacement = .topBarTrailing

    var body: some ToolbarContent {
        ToolbarItem(placement: placement) {
            CoinPill(value: value)
        }
        .hideSharedBackgroundIfAvailable()
    }
}

struct PressedButton: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reducedMotion
    @Environment(\.isEnabled) private var isEnabled
    let accented: Bool
    var wood: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        let kind: NineSliceKind = !isEnabled ? .cardLocked : (accented ? .btnPrimary : (wood ? .tabInactive : .btnSecondary))
        configuration.label
            .font(.system(.subheadline, design: .serif, weight: .heavy))
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(minHeight: 46)
            .foregroundStyle(isEnabled ? Ink.paper : Ink.paper.opacity(0.65))
            .shadow(color: .black.opacity(0.55), radius: 1.5, y: 1)
            .background { NineSliceBox(kind: kind) }
            .opacity(isEnabled ? (configuration.isPressed ? 0.90 : 1.0) : 0.72)
            .scaleEffect(configuration.isPressed && !reducedMotion ? 0.96 : 1.0)
            .animation(.spring(response: 0.22, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct GameSegmentControl<Option: Hashable>: View {
    @Environment(\.accessibilityReduceMotion) private var reducedMotion
    let options: [(title: String, value: Option)]
    @Binding var selection: Option

    var body: some View {
        AdaptiveColumns(gap: 6) {
            ForEach(options.indices, id: \.self) { idx in
                let item = options[idx]
                let active = selection == item.value
                Button {
                    GameAudio.shared.play(.tap)
                    withAnimation(reducedMotion ? nil : .easeOut(duration: 0.18)) {
                        selection = item.value
                    }
                } label: {
                    Text(item.title)
                        .font(.system(.subheadline, design: .serif, weight: .bold))
                        .foregroundStyle(active ? Ink.paper : Ink.paper.opacity(0.82))
                        .shadow(color: .black.opacity(0.45), radius: 1, y: 1)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 4)
                        .frame(maxWidth: .infinity, minHeight: 44, maxHeight: .infinity)
                        .background {
                            NineSliceBox(kind: active ? .tabActive : .tabInactive)
                        }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(active ? .isSelected : [])
            }
        }
    }
}

struct GameProgressTrack: View {
    let value: Double
    let total: Double
    var tint: Color = Ink.green
    var height: CGFloat = 14

    private var ratio: Double {
        guard total > 0 else { return 0 }
        return max(0, min(1, value / total))
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                NineSliceBox(kind: .hpTrack)
                let innerWidth = max(0, (proxy.size.width - 8) * ratio)
                if innerWidth > 2 {
                    Capsule()
                        .fill(
                            LinearGradient(colors: [tint.opacity(0.95), tint, tint.opacity(0.78)],
                                           startPoint: .top, endPoint: .bottom)
                        )
                        .frame(width: innerWidth, height: max(4, proxy.size.height - 6))
                        .padding(.horizontal, 4)
                }
            }
        }
        .frame(height: height)
    }
}

struct RibbonBannerTitle: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.system(.headline, design: .serif, weight: .black))
            .foregroundStyle(Ink.paper)
            .shadow(color: .black.opacity(0.6), radius: 1.5, y: 1)
            .padding(.horizontal, 36)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background { NineSliceBox(kind: .ribbonHeader) }
            .accessibilityAddTraits(.isHeader)
    }
}

struct Portrait: View {
    let hero: HeroID

    var body: some View {
        Image(hero.rawValue)
            .resizable()
            .scaledToFill()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipped()
            .accessibilityHidden(true)
    }
}

struct ItemIllustration: View {
    let item: Item
    var size: CGFloat = 62

    var body: some View {
        ZStack {
            NineSliceBox(kind: .cardActive)
            Image("item-\(item.rawValue)")
                .resizable()
                .scaledToFit()
                .padding(6)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

struct SectionTitle: View {
    let title: String
    var detail: String? = nil
    var onDark: Bool = false
    var iconName: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 7) {
                if let iconName {
                    Image(iconName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 22, height: 22)
                        .accessibilityHidden(true)
                }
                Text(title)
                    .font(.system(.title3, design: .serif, weight: .black))
                    .foregroundStyle(Ink.gold)
                    .shadow(color: .black.opacity(0.65), radius: 2, y: 1)
                    .accessibilityAddTraits(.isHeader)
            }
            if let detail {
                Text(detail)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(Ink.inkSub)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct BriefingScrollCard: View {
    let briefing: StageBriefing

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Square gilded avatar portrait (no empty bottom nameplate!)
            ZStack(alignment: .bottomTrailing) {
                Portrait(hero: briefing.speaker)
                    .frame(width: 56, height: 56)
                    .clipShape(.rect(cornerRadius: 8))
                    .padding(5)
                    .background { NineSliceBox(kind: .cardActive) }
                Image(briefing.speaker.info.faction.crestAsset)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .offset(x: 4, y: 4)
            }
            .frame(width: 66, height: 66)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 6) {
                    Text(briefing.speaker.info.name)
                        .font(.system(.subheadline, design: .serif, weight: .black))
                        .foregroundStyle(Ink.vermilion)
                    Text(briefing.speaker.info.title)
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(Ink.paper)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background { NineSliceBox(kind: .tagVermilion) }
                }
                Text(briefing.line)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(Ink.inkDark)
                    .fixedSize(horizontal: false, vertical: true)
                Text("军师提示：\(briefing.tip)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Ink.green)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background { NineSliceBox(kind: .cardParchment) }
    }
}

// MARK: - View Modifiers

extension View {
    func gameCard(_ kind: NineSliceKind = .cardParchment) -> some View {
        background { NineSliceBox(kind: kind) }
    }

    func inkPanel(radius: CGFloat = 14) -> some View {
        background { NineSliceBox(kind: .cardParchment) }
    }

    func inkPage(backdrop: GameBackdropKind = .hall) -> some View {
        frame(maxWidth: .infinity, maxHeight: .infinity)
            .background { GameBackdrop(kind: backdrop) }
            .foregroundStyle(Ink.inkDark)
            .toolbarColorScheme(.dark, for: .navigationBar)
    }

    func scenePadding() -> some View {
        padding(.horizontal, 16)
            .padding(.top, 10)
            .padding(.bottom, 26)
    }
}

// MARK: - Global UIKit Cartoon Wood Navigation & Tab Chrome

enum GameChromeAppearance {
    @MainActor
    static func install() {
        let nav = UINavigationBarAppearance()
        nav.configureWithOpaqueBackground()
        nav.backgroundColor = UIColor(red: 0.25, green: 0.14, blue: 0.09, alpha: 0.96)
        if let woodImg = UIImage(named: "ui_top_bar") {
            nav.backgroundImage = woodImg.resizableImage(withCapInsets: UIEdgeInsets(top: 2, left: 16, bottom: 6, right: 16), resizingMode: .stretch)
        }
        nav.shadowColor = UIColor(red: 0.94, green: 0.74, blue: 0.30, alpha: 0.5)
        let titleColor = UIColor(red: 0.99, green: 0.92, blue: 0.72, alpha: 1.0)
        nav.titleTextAttributes = [
            .foregroundColor: titleColor,
            .font: UIFont(descriptor: UIFontDescriptor.preferredFontDescriptor(withTextStyle: .headline).withDesign(.serif) ?? UIFontDescriptor.preferredFontDescriptor(withTextStyle: .headline), size: 19)
        ]
        nav.largeTitleTextAttributes = [
            .foregroundColor: titleColor,
            .font: UIFont(descriptor: UIFontDescriptor.preferredFontDescriptor(withTextStyle: .largeTitle).withDesign(.serif) ?? UIFontDescriptor.preferredFontDescriptor(withTextStyle: .largeTitle), size: 30)
        ]
        UINavigationBar.appearance().standardAppearance = nav
        UINavigationBar.appearance().scrollEdgeAppearance = nav
        UINavigationBar.appearance().compactAppearance = nav
        UINavigationBar.appearance().tintColor = UIColor(red: 0.99, green: 0.82, blue: 0.36, alpha: 1.0)

        let tab = UITabBarAppearance()
        tab.configureWithOpaqueBackground()
        tab.backgroundColor = UIColor(red: 0.13, green: 0.08, blue: 0.06, alpha: 0.96)
        let normalColor = UIColor(red: 0.76, green: 0.68, blue: 0.56, alpha: 0.92)
        let activeColor = UIColor(red: 0.99, green: 0.80, blue: 0.34, alpha: 1.0)
        for item in [tab.stackedLayoutAppearance, tab.inlineLayoutAppearance, tab.compactInlineLayoutAppearance] {
            item.normal.iconColor = normalColor
            item.normal.titleTextAttributes = [.foregroundColor: normalColor]
            item.selected.iconColor = activeColor
            item.selected.titleTextAttributes = [.foregroundColor: activeColor]
        }
        UITabBar.appearance().standardAppearance = tab
        UITabBar.appearance().scrollEdgeAppearance = tab
        UITabBar.appearance().tintColor = activeColor
        UITabBar.appearance().unselectedItemTintColor = normalColor
    }
}
