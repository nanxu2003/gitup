import SwiftUI

// MARK: - Screenshot #5 Replication: 欧皇千抽 · 圣灵十连点将台

struct SummonView: View {
    let store: GameStore
    @State private var results: [SummonPull] = []
    @State private var revealedCount = 0
    @State private var spotlightIndex = 0
    @State private var burstFlash: Double = 0

    private let featuredHeroes: [HeroID] = [.lvbu, .guanyu, .zhaoyun, .zhugeliang, .zhouyu, .caocao]

    private var featuredHero: HeroID {
        featuredHeroes[spotlightIndex % featuredHeroes.count]
    }

    var body: some View {
        ZStack {
            GameBackdrop(kind: .summonAltar)

            // Subtle golden summon burst overlay
            RadialGradient(
                colors: [Ink.gold.opacity(0.45 * burstFlash), .clear],
                center: .center, startRadius: 10, endRadius: 340
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)

            VStack(spacing: 0) {
                // Top 千抽 Status Banner
                summonTopHUD
                    .padding(.horizontal, 14)
                    .padding(.top, 8)

                if results.isEmpty {
                    ScrollView(showsIndicators: false) {
                        altarShowcaseBody
                            .padding(.horizontal, 16)
                            .padding(.top, 12)
                            .padding(.bottom, 20)
                    }
                } else {
                    ScrollView(showsIndicators: false) {
                        staggeredResultsView
                            .padding(.horizontal, 12)
                            .padding(.top, 10)
                            .padding(.bottom, 16)
                    }
                }

                // Bottom Action Bar (Matching Screenshot #5: 确定 + 再抽10次)
                summonBottomControls
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 14)
            }
        }
        .navigationTitle("千抽点将")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
            GameNavTitle(title: "千抽圣灵点将")
            WalletToolbar(value: store.save.coins)
        }
    }

    // MARK: - Top HUD: 千抽狂送 Banner & Remaining Tickets

    private var summonTopHUD: some View {
        HStack(spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "sparkles")
                    .font(.caption.bold())
                    .foregroundStyle(Ink.gold)
                Text("开局送千抽 · 已抽 \(store.save.totalSummons) 次")
                    .font(.caption.bold().monospacedDigit())
                    .foregroundStyle(Ink.paper)
                    .lineLimit(1)
            }
            .padding(.horizontal, 11)
            .padding(.vertical, 6)
            .background { NineSliceBox(kind: .logBar) }

            Spacer(minLength: 4)

            HStack(spacing: 5) {
                Image("ico_coin")
                    .resizable().scaledToFit().frame(width: 16, height: 16)
                Text("可抽 \(store.save.coins) 次")
                    .font(.caption.bold().monospacedDigit())
                    .foregroundStyle(Ink.gold)
                    .accessibilityIdentifier("summon-coins")
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background { NineSliceBox(kind: .tagVermilion) }
        }
    }

    // MARK: - Pre-Pull Altar Showcase

    private var altarShowcaseBody: some View {
        VStack(spacing: 14) {
            // Bold 千抽圣灵武将 Header
            VStack(spacing: 4) {
                Text("千抽圣灵 · 欧皇点将")
                    .font(.system(size: 26, weight: .black, design: .serif))
                    .foregroundStyle(
                        LinearGradient(colors: [Color(red: 1.0, green: 0.94, blue: 0.68), Ink.gold, Color(red: 0.95, green: 0.56, blue: 0.16)],
                                       startPoint: .top, endPoint: .bottom)
                    )
                    .shadow(color: .black.opacity(0.75), radius: 6, y: 2)
                Text("无损秒换阵容 · 十连必出 S+ 圣灵武将")
                    .font(.caption.bold())
                    .foregroundStyle(Ink.paper.opacity(0.9))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 4)
                    .background { NineSliceBox(kind: .logBar) }
            }

            // Large 3D Chibi S+ Featured Hero Card
            ZStack {
                Circle()
                    .fill(RadialGradient(colors: [Ink.vermilion.opacity(0.45), Ink.gold.opacity(0.22), .clear],
                                         center: .center, startRadius: 16, endRadius: 128))
                    .frame(width: 240, height: 240)

                SummonHeroCard(
                    hero: featuredHero,
                    isNew: !store.save.unlocked.contains(featuredHero),
                    bonusCoins: 0,
                    compact: false
                )
                .frame(width: 178, height: 236)
                .shadow(color: Ink.vermilion.opacity(0.55), radius: 18, y: 6)
            }

            // Featured S+ Pool Switcher Strip
            HStack(spacing: 8) {
                ForEach(Array(featuredHeroes.enumerated()), id: \.offset) { idx, hero in
                    let selected = idx == (spotlightIndex % featuredHeroes.count)
                    Button {
                        GameAudio.shared.play(.tap)
                        withAnimation(.spring(response: 0.32, dampingFraction: 0.8)) {
                            spotlightIndex = idx
                        }
                    } label: {
                        Portrait(hero: hero)
                            .frame(width: 44, height: 44)
                            .clipShape(.rect(cornerRadius: 8))
                            .overlay {
                                Image(selected ? "frame_rarity_sp" : "frame_rarity_b")
                                    .resizable()
                                    .interpolation(.high)
                            }
                            .scaleEffect(selected ? 1.1 : 0.94)
                    }
                    .buttonStyle(.plain)
                }
            }

            // Pity & Codex Progress Plaque
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("已解锁圣灵名将：\(store.save.unlocked.count) / \(HeroID.allCases.count)")
                        .font(.caption.bold())
                        .foregroundStyle(Ink.gold)
                    Text("开局赠送 1,000 铜钱，1 铜钱即抽 1 次 · 重复 S+ 返 2 币、A 返 1 币")
                        .font(.caption2)
                        .foregroundStyle(Ink.paper.opacity(0.84))
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background { NineSliceBox(kind: .cardBoss) }
        }
    }

    // MARK: - Screenshot #5 Exact 2-3-3-2 Staggered 10-Card Summon Grid

    private var staggeredResultsView: some View {
        VStack(spacing: 10) {
            // Result Header Ribbon
            HStack(spacing: 8) {
                Text(results.count == 10 ? "欧皇十连 · 圣灵降临" : "圣灵单抽 · 武将入阵")
                    .font(.system(.headline, design: .serif, weight: .black))
                    .foregroundStyle(Ink.gold)
                Spacer()
                let totalBonus = results.reduce(0) { $0 + $1.bonusCoins }
                if totalBonus > 0 {
                    HStack(spacing: 4) {
                        Image("ico_coin").resizable().scaledToFit().frame(width: 14, height: 14)
                        Text("转化 +\(totalBonus)")
                            .font(.caption2.bold().monospacedDigit())
                            .foregroundStyle(Ink.gold)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background { NineSliceBox(kind: .logBar) }
                }
            }
            .padding(.horizontal, 6)

            if results.count == 10 {
                // Exact 2 - 3 - 3 - 2 staggered diamond formation matching Screenshot #5, fitting all 10 cards on screen!
                VStack(spacing: 7) {
                    cardRow(indices: [0, 1])
                    cardRow(indices: [2, 3, 4])
                    cardRow(indices: [5, 6, 7])
                    cardRow(indices: [8, 9])
                }
            } else if let only = results.first {
                SummonHeroCard(hero: only.hero, isNew: only.isNew, bonusCoins: only.bonusCoins, compact: false)
                    .frame(width: 184, height: 244)
                    .padding(.vertical, 24)
            }
        }
    }

    private func cardRow(indices: [Int]) -> some View {
        HStack(spacing: 11) {
            ForEach(indices, id: \.self) { idx in
                if idx < results.count {
                    let item = results[idx]
                    let shown = idx < revealedCount
                    SummonHeroCard(hero: item.hero, isNew: item.isNew, bonusCoins: item.bonusCoins, compact: true)
                        .frame(width: 90, height: 116)
                        .scaleEffect(shown ? 1.0 : 0.72)
                        .opacity(shown ? 1.0 : 0.0)
                        .animation(.spring(response: 0.36, dampingFraction: 0.75), value: revealedCount)
                }
            }
        }
    }

    // MARK: - Bottom Action Controls (Matching Screenshot #5)

    private var summonBottomControls: some View {
        VStack(spacing: 8) {
            HStack(spacing: 12) {
                if results.isEmpty {
                    Button {
                        triggerSummon(count: 1)
                    } label: {
                        VStack(spacing: 1) {
                            Text("单抽试手")
                                .font(.system(.subheadline, design: .serif, weight: .black))
                            Text("消耗 1 铜钱")
                                .font(.system(size: 10, weight: .bold))
                                .opacity(0.88)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PressedButton(accented: false))
                    .disabled(store.save.coins < 1)
                    .accessibilityIdentifier("summon-one")

                    Button {
                        triggerSummon(count: 10)
                    } label: {
                        VStack(spacing: 1) {
                            Text("圣灵十连抽")
                                .font(.system(.headline, design: .serif, weight: .black))
                            Text("10 铜钱 · 必出 S+ 圣灵")
                                .font(.system(size: 10, weight: .bold))
                                .opacity(0.92)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PressedButton(accented: true))
                    .disabled(store.save.coins < 10)
                    .accessibilityIdentifier("summon-ten")
                } else {
                    Button {
                        GameAudio.shared.play(.tap)
                        withAnimation(.easeOut(duration: 0.22)) {
                            results = []
                            revealedCount = 0
                        }
                    } label: {
                        Text("确定")
                            .font(.system(.headline, design: .serif, weight: .black))
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PressedButton(accented: false, wood: true))
                    .accessibilityIdentifier("summon-confirm")

                    Button {
                        triggerSummon(count: 10)
                    } label: {
                        HStack(spacing: 6) {
                            Text("再抽 10 次")
                                .font(.system(.headline, design: .serif, weight: .black))
                            Text("(10 铜钱)")
                                .font(.caption.bold().monospacedDigit())
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PressedButton(accented: true))
                    .disabled(store.save.coins < 10)
                    .accessibilityIdentifier("summon-ten-again")
                }
            }

            Text("千抽圣灵福利 · 开局直赠千枚铜钱 · 全离线免费畅抽")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(Ink.gold.opacity(0.86))
        }
    }

    private func triggerSummon(count: Int) {
        let pulled = store.performSummon(count: count)
        guard !pulled.isEmpty else { return }
        GameAudio.shared.play(.recruit)
        results = pulled
        revealedCount = 0
        burstFlash = 1.0
        withAnimation(.easeOut(duration: 0.55)) {
            burstFlash = 0
        }
        // Crisp staggered cascade reveal (finite, XCUITest-friendly)
        let isTest = ProcessInfo.processInfo.environment["LITTLE_BANNERS_TEST_SAVE"] != nil
        if isTest {
            revealedCount = pulled.count
        } else {
            Task { @MainActor in
                for i in 1...pulled.count {
                    revealedCount = i
                    try? await Task.sleep(for: .milliseconds(45))
                }
            }
        }
    }
}

// MARK: - Ornate Rarity Gacha Card (Using Extracted Hollow S+ / A / B Frames)

struct SummonHeroCard: View {
    let hero: HeroID
    let isNew: Bool
    let bonusCoins: Int
    let compact: Bool

    private var rarity: HeroRarity { hero.rarity }

    private var badgeColor: Color {
        switch rarity {
        case .sp: Color(red: 0.86, green: 0.14, blue: 0.12)
        case .a: Color(red: 0.56, green: 0.22, blue: 0.84)
        case .b: Color(red: 0.16, green: 0.48, blue: 0.86)
        }
    }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let inset: CGFloat = compact ? 6 : 11

            ZStack {
                // Hero portrait strictly constrained & clipped inside the hollow frame window (zero bleed!)
                Portrait(hero: hero)
                    .scaledToFill()
                    .frame(width: max(1, w - inset * 2), height: max(1, h - inset * 2))
                    .clipped()
                    .clipShape(.rect(cornerRadius: compact ? 7 : 13))

                // Bottom dark vignette for crisp star + hero name legibility
                LinearGradient(
                    colors: [.clear, .clear, Color.black.opacity(0.88)],
                    startPoint: .top, endPoint: .bottom
                )
                .frame(width: max(1, w - inset * 2), height: max(1, h - inset * 2))
                .clipShape(.rect(cornerRadius: compact ? 7 : 13))

                // Hollow transparent ornate metallic rarity frame overlaid cleanly on top!
                Image(rarity.frameAsset)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: w, height: h)
                    .accessibilityHidden(true)

                // Top-Left Rarity Tag (S+ / A / B) + Top-Right NEW badge
                VStack {
                    HStack(alignment: .top, spacing: 2) {
                        Text(rarity.rawValue)
                            .font(.system(size: compact ? 9 : 14, weight: .black, design: .rounded))
                            .foregroundStyle(rarity == .sp ? Ink.gold : .white)
                            .padding(.horizontal, compact ? 4 : 8)
                            .padding(.vertical, compact ? 1.5 : 3)
                            .background(badgeColor, in: RoundedRectangle(cornerRadius: 4))
                            .overlay(RoundedRectangle(cornerRadius: 4).stroke(Ink.gold.opacity(0.85), lineWidth: 1))
                            .shadow(color: .black.opacity(0.6), radius: 2, y: 1)

                        Spacer(minLength: 2)

                        if isNew {
                            Text("新将")
                                .font(.system(size: compact ? 8 : 11, weight: .black))
                                .foregroundStyle(Ink.ground)
                                .padding(.horizontal, compact ? 4 : 7)
                                .padding(.vertical, 1.5)
                                .background(Ink.gold, in: Capsule())
                        } else if bonusCoins > 0 {
                            Text("+\(bonusCoins)币")
                                .font(.system(size: compact ? 8 : 10, weight: .bold).monospacedDigit())
                                .foregroundStyle(Ink.gold)
                                .padding(.horizontal, 4)
                                .padding(.vertical, 1.5)
                                .background(Color.black.opacity(0.72), in: Capsule())
                        }
                    }
                    .padding(.horizontal, compact ? 7 : 14)
                    .padding(.top, compact ? 7 : 14)

                    Spacer()

                    // Stars + Name Footer
                    VStack(spacing: compact ? 1 : 3) {
                        HStack(spacing: 1) {
                            ForEach(0..<rarity.stars, id: \.self) { _ in
                                Image(systemName: "star.fill")
                                    .font(.system(size: compact ? 6.5 : 11))
                                    .foregroundStyle(rarity == .sp ? Ink.gold : Color(red: 1.0, green: 0.86, blue: 0.40))
                            }
                        }
                        Text(hero.info.name)
                            .font(.system(size: compact ? 10.5 : 17, weight: .black, design: .serif))
                            .foregroundStyle(Ink.paper)
                            .shadow(color: .black, radius: 2, y: 1)
                        if !compact {
                            Text("\(hero.info.faction.rawValue) · \(hero.info.title)")
                                .font(.caption2.bold())
                                .foregroundStyle(Ink.gold)
                        }
                    }
                    .padding(.bottom, compact ? 8 : 16)
                }
                .frame(width: w, height: h)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(rarity.rawValue) \(hero.info.name)")
    }
}
