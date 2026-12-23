import SwiftUI

// MARK: - Screenshot #2 Replication: 探烁王城 · 立体浮岛王城沙盘 + 千抽圣灵入口

struct AdventureView: View {
    let store: GameStore
    @Binding var battle: BattleSession?
    var replayPrologue: () -> Void = {}
    @State private var path: [StageID] = []
    @State private var chapter: ChapterID = .river
    @State private var restart = false
    @State private var settings = false

    private var current: Bool { store.campaign.chapter == chapter }
    private var unlocked: Bool { chapter.requirement.map(store.save.clears.contains) ?? true }
    private var route: [StageID] { CampaignBook.route(chapter) }
    private var activeSuppression: Threat? {
        current ? CampaignBook.suppression(chapter, branch: store.campaign.branch) : nil
    }
    private var nextStages: [StageID] {
        guard current else { return [] }
        return store.campaign.available
    }
    private var leadAllyHero: HeroID {
        store.save.equipped.compactMap { $0 }.first?.hero ?? .guanyu
    }

    var body: some View {
        NavigationStack(path: $path) { content }
    }

    private var content: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 10) {
                // 1. Top Player HUD Bar (Matching Screenshot #2: Avatar, Lv, Power, Coins & 千抽令)
                royalTopHUD

                // 2. Chapter Emblem Title + Scrollable 12-Chapter Switcher
                chapterHeaderBar

                // 3. Pending Interrupted Battle Recovery (if any)
                if let pending = store.save.pending {
                    pendingResumeCard(pending)
                }

                // 4. Center Royal City Isometric Castle Map Flanked by Floating Gold Medallions (Screenshot #2!)
                royalIsometricMapSection

                // 5. Chapter Complete Banner OR Locked Chapter Banner
                if current && store.campaign.complete {
                    chapterCompleteCard
                } else if !current && unlocked {
                    switchChapterBanner
                } else if !unlocked, let req = chapter.requirement {
                    lockedChapterBanner(requirement: req)
                }

                // 6. Prominent Bottom 千抽圣灵武将 Promo Strip + 演武场 Quick Entry
                bottomPromoStrip
            }
            .padding(.horizontal, 12)
            .padding(.top, 8)
            .padding(.bottom, 18)
        }
        .inkPage(backdrop: .royalCity)
        .navigationTitle("超凡三国")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
            GameNavTitle(title: "超凡三国")
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    GameAudio.shared.play(.tap)
                    settings = true
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "gearshape.fill")
                            .font(.caption.bold())
                            .foregroundStyle(Ink.gold)
                        Text("设置")
                            .font(.system(.caption, design: .serif, weight: .bold))
                            .foregroundStyle(Ink.gold)
                    }
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background { NineSliceBox(kind: .logBar) }
                }
                .accessibilityLabel("设置")
                .accessibilityIdentifier("open-settings")
            }
            WalletToolbar(value: store.save.coins)
        }
        .sheet(isPresented: $settings) { SettingsView(store: store) }
        .navigationDestination(for: StageID.self) { stage in
            PreparationView(store: store, stage: stage, present: { battle = $0 })
        }
        .confirmationDialog("重新出征", isPresented: $restart, titleVisibility: .visible) {
            Button("开启\(chapter.name)") { store.startChapter(chapter) }
            Button("取消", role: .cancel) { }
        } message: {
            Text("本次路线与章内名册会重置。图鉴、通关记录和铜钱跨章保留。")
        }
        .onAppear { chapter = store.campaign.chapter }
        .onChange(of: battle?.id) { old, new in
            if let old, new == nil, let last = store.save.last,
               last.battle.id == old, last.success, path.last == last.battle.stage {
                path.removeLast()
            }
        }
    }

    // MARK: - 1. Top Player HUD Bar (Screenshot #2)

    private var royalTopHUD: some View {
        HStack(spacing: 8) {
            ZStack(alignment: .bottomTrailing) {
                Portrait(hero: leadAllyHero)
                    .frame(width: 40, height: 40)
                    .clipShape(.rect(cornerRadius: 8))
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(Ink.gold, lineWidth: 1.8))
                Text("Lv.\(max(1, store.save.clears.count + 1))")
                    .font(.system(size: 8, weight: .black, design: .rounded))
                    .foregroundStyle(Ink.ground)
                    .padding(.horizontal, 4)
                    .padding(.vertical, 1)
                    .background(Ink.gold, in: Capsule())
                    .offset(x: 3, y: 3)
            }

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 5) {
                    Text("超凡主公")
                        .font(.system(.caption, design: .serif, weight: .black))
                        .foregroundStyle(Ink.paper)
                    Text("千抽圣灵")
                        .font(.system(size: 9, weight: .black))
                        .foregroundStyle(Ink.gold)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 1)
                        .background { NineSliceBox(kind: .tagVermilion) }
                }
                HStack(spacing: 4) {
                    Image("ico_battle").resizable().scaledToFit().frame(width: 12, height: 12)
                    Text("战力 \(store.save.teamPower)")
                        .font(.system(size: 11, weight: .black, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(Ink.gold)
                }
            }

            Spacer(minLength: 4)

            // Prominent 千抽 Copper Coin Quick Entry right in Top HUD!
            NavigationLink {
                SummonView(store: store)
            } label: {
                HStack(spacing: 5) {
                    Image("ico_coin")
                        .resizable().scaledToFit().frame(width: 18, height: 18)
                    VStack(alignment: .trailing, spacing: 0) {
                        Text("铜钱千抽")
                            .font(.system(size: 8, weight: .bold))
                            .foregroundStyle(Ink.paper.opacity(0.88))
                        Text("可抽 \(store.save.coins) 次")
                            .font(.system(size: 11, weight: .black, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(Ink.gold)
                    }
                }
                .padding(.horizontal, 9)
                .padding(.vertical, 5)
                .background { NineSliceBox(kind: .tagVermilion) }
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("hud-summon")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background { NineSliceBox(kind: .logBar) }
    }

    // MARK: - 2. Chapter Royal Crest Title + 12-Chapter Switcher

    private var chapterHeaderBar: some View {
        VStack(spacing: 7) {
            HStack(spacing: 6) {
                Text("第\(chapter.number)卷 ·")
                    .font(.system(.subheadline, design: .serif, weight: .bold))
                    .foregroundStyle(Ink.paper)
                    .shadow(color: .black.opacity(0.75), radius: 3, y: 1)
                Text(chapter.name)
                    .font(.system(size: 24, weight: .black, design: .serif))
                    .foregroundStyle(
                        LinearGradient(colors: [Color(red: 1.0, green: 0.96, blue: 0.78), Ink.gold, Color(red: 0.95, green: 0.62, blue: 0.16)],
                                       startPoint: .top, endPoint: .bottom)
                    )
                    .shadow(color: .black.opacity(0.85), radius: 5, y: 2)
                Image(systemName: "rhombus.fill")
                    .font(.system(size: 8))
                    .foregroundStyle(Ink.gold)
                    .shadow(color: .black, radius: 2)
                Text("千抽王城")
                    .font(.caption.bold())
                    .foregroundStyle(Ink.gold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background { NineSliceBox(kind: .logBar) }
            }

            // Scrollable 12-Chapter Switcher Pills (preserves exact "赤壁夜渡" / "剑门风起" button labels!)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(ChapterID.allCases) { item in
                        let active = chapter == item
                        let isUnlocked = item.requirement.map(store.save.clears.contains) ?? true
                        Button {
                            GameAudio.shared.play(.tap)
                            withAnimation(.easeOut(duration: 0.2)) { chapter = item }
                        } label: {
                            HStack(spacing: 3) {
                                if !isUnlocked {
                                    Image(systemName: "lock.fill")
                                        .font(.system(size: 8))
                                        .foregroundStyle(Ink.muted)
                                }
                                Text(item.name)
                                    .font(.system(size: 11, weight: .black, design: .serif))
                                    .foregroundStyle(active ? Ink.paper : Ink.gold)
                                    .lineLimit(1)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background { NineSliceBox(kind: active ? .tagVermilion : .logBar) }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(item.name)
                    }
                }
                .padding(.horizontal, 2)
            }
        }
    }

    // MARK: - 3. Isometric Royal City Stronghold Map (Screenshot #2 Exact 6-Castle Tiers!)

    private var royalIsometricMapSection: some View {
        ZStack(alignment: .top) {
            // 6 Tiered Isometric Castles arranged cleanly across the sunlit green valley
            VStack(spacing: 5) {
                // Tier 1 (Top Center): Opening Stronghold (route[0], e.g. 白马渡口 / 栈道前哨)
                HStack {
                    Spacer(minLength: 62)
                    castleNode(route[0], keepIndex: 1, tag: "首关")
                        .frame(maxWidth: 180)
                    Spacer(minLength: 62)
                }

                // Tier 2 (Symmetric Equal Pair via EqualColumns): Branch A & Branch B (route[1] & route[2])
                EqualColumns(gap: 10) {
                    castleNode(route[1], keepIndex: 2, tag: "分岔上")
                    castleNode(route[2], keepIndex: 3, tag: "分岔下")
                }
                .padding(.horizontal, 6)

                // Tier 3 (Symmetric Equal Pair): Mid Stage 1 & Mid Stage 2 (route[3] & route[4])
                EqualColumns(gap: 10) {
                    castleNode(route[3], keepIndex: 4, tag: "中军")
                    castleNode(route[4], keepIndex: 5, tag: "前营")
                }
                .padding(.horizontal, 6)

                // Tier 4 (Grand Citadel Center): Chapter Boss Fortress (route[5])
                castleNode(route[5], keepIndex: 6, tag: "王城首领", isBossKeep: true)
                    .frame(maxWidth: 224)
            }
            .padding(.top, 2)

            // Floating Side Action Medallions (Matching Screenshot #2 Left & Right Icons!)
            HStack(alignment: .top) {
                // Left Vertical Medallions: 全境80关图卷 + 演武场
                VStack(spacing: 10) {
                    NavigationLink {
                        CampaignAtlasView(
                            store: store,
                            onSelectChapter: { selected in chapter = selected },
                            onReplayPrologue: replayPrologue
                        )
                    } label: {
                        floatingMedallion(icon: "ico_scroll", title: "全境80关", badge: "\(store.save.clears.count)/80")
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("open-atlas")

                    NavigationLink {
                        DrillListView(store: store, battle: $battle)
                    } label: {
                        floatingMedallion(icon: "ico_formation", title: "演武场", badge: "\(store.save.progress(.drills))/8")
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("open-arena")
                }

                Spacer()

                // Right Vertical Medallions: 千抽十连 + 序章/重征
                VStack(spacing: 10) {
                    NavigationLink {
                        SummonView(store: store)
                    } label: {
                        floatingMedallion(icon: "emblem_victory", title: "千抽点将", badge: "送千抽", highlight: true)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("open-summon")

                    Button {
                        GameAudio.shared.play(.tap)
                        if current && store.campaign.step > 0 {
                            restart = true
                        } else {
                            replayPrologue()
                        }
                    } label: {
                        floatingMedallion(
                            icon: "ico_bag",
                            title: current && store.campaign.step > 0 ? "重征本章" : "开场序章",
                            badge: nil
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.top, 2)
        }
    }

    private func floatingMedallion(icon: String, title: String, badge: String?, highlight: Bool = false) -> some View {
        VStack(spacing: 2) {
            ZStack(alignment: .topTrailing) {
                Image(icon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 28, height: 28)
                    .padding(8)
                    .background {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: highlight
                                        ? [Color(red: 0.78, green: 0.16, blue: 0.12), Color(red: 0.34, green: 0.08, blue: 0.05)]
                                        : [Color(red: 0.28, green: 0.20, blue: 0.14), Color(red: 0.14, green: 0.09, blue: 0.06)],
                                    center: .center, startRadius: 2, endRadius: 24
                                )
                            )
                            .overlay(Circle().stroke(highlight ? Ink.gold : Ink.gold.opacity(0.75), lineWidth: 2))
                            .shadow(color: .black.opacity(0.55), radius: 5, y: 2)
                    }

                if let badge {
                    Text(badge)
                        .font(.system(size: 8, weight: .black, design: .rounded))
                        .foregroundStyle(highlight ? Ink.ground : Ink.paper)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 1)
                        .background(highlight ? Ink.gold : Ink.vermilion, in: Capsule())
                        .offset(x: 4, y: -3)
                }
            }
            Text(title)
                .font(.system(size: 10, weight: .black, design: .serif))
                .foregroundStyle(Ink.paper)
                .shadow(color: .black, radius: 2, y: 1)
        }
        .frame(width: 56)
    }

    private func castleNode(_ id: StageID, keepIndex: Int, tag: String, isBossKeep: Bool = false) -> some View {
        let enc = CampaignBook.encounter(id)
        let story = CampaignStory.story(for: id)
        let playable = current && nextStages.contains(id) && store.save.pending == nil
        let cleared = store.save.clears.contains(id)
        let leadEnemy = enc.enemies.last?.hero ?? enc.enemies.first?.hero

        return NavigationLink(value: id) {
            VStack(spacing: 3) {
                // Floating Hero Avatar Pin + Green/Gold Progress Bar above Active Castle (Screenshot #2!)
                if playable {
                    HStack(spacing: 4) {
                        Portrait(hero: leadEnemy ?? leadAllyHero)
                            .frame(width: 24, height: 24)
                            .clipShape(.rect(cornerRadius: 6))
                            .overlay(RoundedRectangle(cornerRadius: 6).stroke(Ink.gold, lineWidth: 1.5))
                        Text("可出击 · 赏\(enc.reward)")
                            .font(.system(size: 9, weight: .black))
                            .foregroundStyle(Ink.gold)
                    }
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background { NineSliceBox(kind: .tagVermilion) }
                    .shadow(color: .black.opacity(0.55), radius: 4, y: 2)
                }

                // Transparent Isometric Castle Keep Sprite
                ZStack(alignment: .bottom) {
                    if playable || isBossKeep {
                        Ellipse()
                            .fill(
                                RadialGradient(
                                    colors: [(isBossKeep ? Ink.vermilion : Ink.gold).opacity(0.52), .clear],
                                    center: .center, startRadius: 4, endRadius: 56
                                )
                            )
                            .frame(width: isBossKeep ? 128 : 104, height: 32)
                            .offset(y: 4)
                    }

                    Image("castle_keep_\(keepIndex)")
                        .resizable()
                        .scaledToFit()
                        .frame(height: isBossKeep ? 78 : 64)
                        .saturation(playable || cleared || isBossKeep ? 1.0 : 0.78)
                        .shadow(color: .black.opacity(0.45), radius: 6, y: 4)

                    if cleared {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.callout)
                            .foregroundStyle(Ink.jadeBright)
                            .padding(3)
                            .background(Color.black.opacity(0.65), in: Circle())
                            .offset(x: 34, y: -48)
                    }
                }

                // Ornate Castle Nameplate Plaque (Matching "寿安 / 敬法 / 永乐" plaques in Screenshot #2)
                VStack(spacing: 2) {
                    HStack(spacing: 4) {
                        Text(story.episodeNumber)
                            .font(.system(size: 9, weight: .bold).monospacedDigit())
                            .foregroundStyle(Ink.gold)
                        Text(enc.name)
                            .font(.system(size: 12, weight: .black, design: .serif))
                            .foregroundStyle(Ink.paper)
                            .lineLimit(1)
                    }
                    if isBossKeep && activeSuppression != nil, let sup = activeSuppression {
                        Text("已封「\(sup.title)」")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(Ink.jadeBright)
                    } else if enc.isBranch {
                        Text(enc.caption.replacingOccurrences(of: "获胜后，章末首领", with: ""))
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundStyle(Ink.gold.opacity(0.92))
                            .lineLimit(1)
                    } else {
                        Text(cleared ? "已攻克 · \(tag)" : "\(tag) · \(enc.enemies.count)敌")
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundStyle(cleared ? Ink.jadeBright : Ink.muted)
                            .lineLimit(1)
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .frame(maxWidth: .infinity)
                .background { NineSliceBox(kind: playable || isBossKeep ? .tagVermilion : .logBar) }
                .shadow(color: .black.opacity(0.45), radius: 4, y: 2)
            }
            .padding(.horizontal, 4)
            .padding(.vertical, 4)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(id.rawValue)
        .accessibilityHint("进入\(enc.name)备战")
    }

    // MARK: - 4. Pending / Chapter Switch / Locked / Complete Banners

    private func pendingResumeCard(_ pending: BattleSession) -> some View {
        let encounter = CampaignBook.encounter(pending.stage)
        return HStack(spacing: 10) {
            Image("ico_battle").resizable().scaledToFit().frame(width: 28, height: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text("尚有未结算交锋 · \(encounter.name)")
                    .font(.caption.bold())
                    .foregroundStyle(Ink.gold)
                Text("点击立即回到战场继续")
                    .font(.caption2)
                    .foregroundStyle(Ink.paper.opacity(0.85))
            }
            Spacer()
            Button("继续未结算的交锋") {
                GameAudio.shared.play(.battleStart)
                battle = pending
            }
            .buttonStyle(PressedButton(accented: true))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background { NineSliceBox(kind: .cardBoss) }
    }

    private var chapterCompleteCard: some View {
        let routesCleared = store.save.routesCleared(in: chapter)
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image("emblem_victory").resizable().scaledToFit().frame(width: 30, height: 30)
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(chapter.name)已平定！（路线 \(routesCleared.count)/2）")
                        .font(.system(.subheadline, design: .serif, weight: .black))
                        .foregroundStyle(Ink.gold)
                    Text("可进军下一卷，或换另一条分岔路线重征本章。")
                        .font(.caption2)
                        .foregroundStyle(Ink.paper.opacity(0.85))
                }
            }
            HStack(spacing: 8) {
                if let next = chapter.next {
                    Button {
                        GameAudio.shared.play(.battleStart)
                        chapter = next
                        store.startChapter(next)
                    } label: {
                        Text("出征 \(next.name)").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PressedButton(accented: true))
                }
                Button {
                    GameAudio.shared.play(.tap)
                    restart = true
                } label: {
                    Text("再征本章").frame(maxWidth: .infinity)
                }
                .buttonStyle(PressedButton(accented: false))
            }
        }
        .padding(14)
        .background { NineSliceBox(kind: .cardBoss) }
    }

    private var switchChapterBanner: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text("当前正在浏览：\(chapter.name)")
                    .font(.caption.bold())
                    .foregroundStyle(Ink.gold)
                Text(chapter.summary)
                    .font(.caption2)
                    .foregroundStyle(Ink.paper.opacity(0.88))
                    .lineLimit(2)
            }
            Spacer()
            Button("出征此卷") {
                GameAudio.shared.play(.battleStart)
                restart = true
            }
            .buttonStyle(PressedButton(accented: true))
        }
        .padding(12)
        .background { NineSliceBox(kind: .cardBoss) }
    }

    private func lockedChapterBanner(requirement: StageID) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "lock.fill").foregroundStyle(Ink.gold)
            Text("通关「\(CampaignBook.encounter(requirement).name)」后解锁出征 · 点击城池可提前侦察敌情")
                .font(.caption2.bold())
                .foregroundStyle(Ink.paper)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background { NineSliceBox(kind: .logBar) }
    }

    // MARK: - 5. Prominent Bottom 千抽圣灵 Promo Strip + 演武场 Quick Link

    private var bottomPromoStrip: some View {
        HStack(spacing: 10) {
            NavigationLink {
                SummonView(store: store)
            } label: {
                HStack(spacing: 9) {
                    Portrait(hero: .lvbu)
                        .frame(width: 44, height: 44)
                        .clipShape(.rect(cornerRadius: 8))
                        .overlay { Image("frame_rarity_sp").resizable() }
                    VStack(alignment: .leading, spacing: 2) {
                        Text("开局送千抽 · 铜钱十连")
                            .font(.system(.caption, design: .serif, weight: .black))
                            .foregroundStyle(Ink.gold)
                            .lineLimit(1)
                        Text("1 铜钱/抽 · 当前可抽 \(store.save.coins) 次 · 必出 S+")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(Ink.paper.opacity(0.9))
                            .lineLimit(1)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right.circle.fill")
                        .foregroundStyle(Ink.gold)
                }
                .padding(.horizontal, 11)
                .padding(.vertical, 9)
                .frame(maxWidth: .infinity)
                .background { NineSliceBox(kind: .cardBoss) }
            }
            .buttonStyle(.plain)
        }
    }
}
