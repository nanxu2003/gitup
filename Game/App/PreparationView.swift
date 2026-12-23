import SwiftUI

struct PreparationView: View {
    let store: GameStore
    let stage: StageID
    let present: (BattleSession) -> Void

    @State private var picked: UUID?
    @State private var trial: [Unit?] = []
    @State private var inspect: HeroID?
    @State private var segment: String = "布阵"
    @State private var briefingOpen = false
    @State private var sellCandidate: Unit?
    @Environment(\.dynamicTypeSize) private var typeSize

    private var enemy: Encounter { CampaignBook.encounter(stage) }
    private var practice: Bool { enemy.trialTeam != nil }
    private var playable: Bool { practice || store.campaign.available.contains(stage) }
    private var formation: [Unit?] { practice ? trial : store.save.equipped }
    private var pickedUnit: Unit? {
        guard let picked else { return nil }
        return practice ? trial.compactMap { $0 }.first(where: { $0.id == picked }) : store.save.units.first(where: { $0.id == picked })
    }
    private var suppression: Threat? {
        guard enemy.boss, CampaignBook.route(store.campaign.chapter).contains(stage) else { return nil }
        return CampaignBook.suppression(store.campaign.chapter, branch: store.campaign.branch)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                RibbonBannerTitle(title: enemy.name)
                StageStoryCard(stage: stage, encounter: enemy)
                if playable {
                    let options = ["布阵", "敌情"]
                        + (practice ? [] : ["整备"])
                        + (stage.mandate != nil ? ["战书"] : [])
                    GameSegmentControl(options: options.map { ($0, $0) }, selection: $segment)
                }

                if !playable || segment == "敌情" {
                    scouting
                } else if segment == "整备" {
                    kit
                } else if segment == "战书", let mandate = stage.mandate {
                    mandateCard(mandate)
                } else {
                    lineup
                    if !practice { recruitment }
                }

                if !playable, let mandate = stage.mandate {
                    mandateCard(mandate)
                }
                battleBriefing
            }
            .scenePadding()
        }
        .inkPage(backdrop: .hall)
        .navigationTitle(practice ? "演武备战" : playable ? "备战" : "关卡预览")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            GameNavTitle(title: practice ? "演武备战" : playable ? "备战" : "关卡预览")
            WalletToolbar(value: store.save.coins)
        }
        .safeAreaInset(edge: .bottom) {
            if playable { footer }
        }
        .alert("遣散武将", item: $sellCandidate) { unit in
            Button("遣散", role: .destructive) {
                store.sell(unit.id)
                picked = nil
            }
            Button("取消", role: .cancel) {}
        } message: { unit in
            Text("遣散\(unit.hero.info.name)后返还 \(store.sellValue(for: unit)) 枚铜钱。")
        }
        .sheet(item: $inspect) { hero in
            NavigationStack { HeroDetailView(hero: hero, owned: store.save.unlocked.contains(hero)) }
        }
        .onAppear {
            if let team = enemy.trialTeam, trial.isEmpty {
                trial = (0..<6).map { slot in team.first { $0.slot == slot }.map { Unit($0.hero) } }
            }
            if !practice && playable { store.select(stage) }
        }
    }

    private var battleBriefing: some View {
        DisclosureGroup(isExpanded: $briefingOpen) {
            BriefingScrollCard(briefing: enemy.briefing)
                .padding(.top, 10)
        } label: {
            Label("军情简报", systemImage: "scroll.fill")
                .font(.subheadline.bold())
                .foregroundStyle(Ink.inkDark)
                .frame(minHeight: 32)
        }
        .tint(Ink.vermilion)
        .padding(.horizontal, 14)
        .padding(.vertical, 7)
        .gameCard(.cardParchment)
    }

    private func mandateCard(_ mandate: FieldMandate) -> some View {
        let completed = store.save.completedMandates.contains(stage)
        let accepted = store.campaign.acceptedMandate == stage
        let canAccept = playable && !completed && store.save.pending == nil
        return VStack(alignment: .leading, spacing: 8) {
            SectionTitle(title: mandate.title, detail: mandate.requirement, iconName: "ico_scroll")
            HStack(spacing: 10) {
                Label(completed ? "战书已完成" : "额外铜钱 +\(mandate.reward)",
                      systemImage: completed ? "checkmark.seal.fill" : "circle.hexagongrid.fill")
                    .font(.caption.bold())
                    .foregroundStyle(completed ? Ink.green : Ink.inkSub)
                Spacer(minLength: 0)
                if canAccept {
                    Button(accepted ? "已接取" : "接下战书") { store.acceptMandate(for: stage) }
                        .buttonStyle(PressedButton(accented: !accepted, wood: accepted))
                        .accessibilityIdentifier("accept-mandate")
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .gameCard(accepted ? .cardActive : .cardParchment)
    }

    private var footer: some View {
        VStack(spacing: 0) {
            Button {
                if let session = store.begin(stage, drillFormation: practice ? trial : nil) { present(session) }
            } label: {
                HStack(spacing: 8) {
                    Image("ico_battle").resizable().scaledToFit().frame(width: 22, height: 22)
                    Text("开始交锋")
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(PressedButton(accented: true))
            .accessibilityIdentifier("start-battle")
            .disabled((!practice && !store.canStartCampaignBattle) || !formation.contains(where: { $0 != nil }))
            .padding(.horizontal, 20)
            .padding(.top, 10)
            .padding(.bottom, 8)
        }
        .background { NineSliceBox(kind: .topBar).ignoresSafeArea(edges: .bottom) }
    }

    private var lineup: some View {
        VStack(alignment: .leading, spacing: 10) {
            let headerLayout = typeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6))
                : AnyLayout(HStackLayout(alignment: .center, spacing: 8))
            headerLayout {
                SectionTitle(
                    title: practice ? "固定演武队" : "己方阵容",
                    detail: practice ? enemy.objective.text :
                        "点选武将换位 · 上阵 \(formation.compactMap { $0 }.count) / \(store.campaign.population)",
                    iconName: "ico_formation"
                )
                if !practice {
                    Button {
                        store.autoArrange(against: enemy)
                    } label: {
                        Text("智能布阵").fixedSize()
                    }
                    .buttonStyle(PressedButton(accented: false))
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                enemyColumnPreviewStrip
                HStack {
                    Text("前排 · 迎敌盾阵")
                        .font(.caption.bold())
                        .foregroundStyle(Ink.gold)
                    Spacer()
                    if !practice {
                        HStack(spacing: 4) {
                            Image("ico_battle").resizable().scaledToFit().frame(width: 14, height: 14)
                            Text("战力 \(store.save.teamPower)")
                                .font(.caption2.bold().monospacedDigit())
                                .foregroundStyle(Ink.gold)
                        }
                    }
                }
                row(0)
                Text("后排 · 奇谋远射")
                    .font(.caption.bold())
                    .foregroundStyle(Ink.gold)
                    .padding(.top, 2)
                row(3)
            }
            .padding(11)
            .background { NineSliceBox(kind: .logBar) }

            // Interactive Selected Hero Tactical Action Card
            if let unit = pickedUnit {
                selectedHeroInspector(unit)
            }

            // Live Faction Synergy Progress Strip
            synergyStrip

            // Reserve Bench
            if !practice && !store.reserve.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("候阵名册（点选可上阵或遣散换铜钱）")
                        .font(.caption.bold())
                        .foregroundStyle(Ink.inkSub)
                    ScrollView(.horizontal) {
                        HStack(spacing: 9) {
                            ForEach(store.reserve) { unit in
                                Button {
                                    GameAudio.shared.play(.tap)
                                    picked = unit.id
                                } label: {
                                    UnitTile(hero: unit.hero, star: unit.star, selected: picked == unit.id)
                                        .frame(width: 78)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .scrollIndicators(.hidden)
                    .accessibilityLabel("候阵武将")
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .gameCard(.cardParchment)
            }
        }
    }

    private var enemyColumnPreviewStrip: some View {
        let colNames = ["左路", "中路", "右路"]
        return EqualColumns(gap: 7) {
            ForEach(0..<3, id: \.self) { col in
                let enemies = enemy.enemies.filter { $0.slot % 3 == col }.sorted { $0.slot < $1.slot }
                Button { segment = "敌情" } label: {
                    VStack(spacing: 3) {
                        Text(colNames[col])
                            .font(.caption2.bold())
                            .foregroundStyle(Ink.gold)
                        HStack(spacing: 4) {
                            if enemies.isEmpty {
                                Text("空").font(.caption2).foregroundStyle(Ink.muted)
                            }
                            ForEach(enemies, id: \.slot) { foe in
                                Portrait(hero: foe.hero)
                                    .frame(width: 24, height: 24)
                                    .clipShape(.rect(cornerRadius: 5))
                            }
                        }
                        .frame(height: 24)
                        .accessibilityHidden(true)
                    }
                    .padding(.horizontal, 4)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background { NineSliceBox(kind: .tabInactive) }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(colNames[col])敌情，\(enemies.map { $0.hero.info.name }.joined(separator: "、"))")
                .accessibilityHint("查看完整敌阵")
            }
        }
    }

    private func selectedHeroInspector(_ unit: Unit) -> some View {
        let info = unit.hero.info
        let isDeployed = store.save.lineup.contains(unit.id)
        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Portrait(hero: unit.hero)
                    .frame(width: 44, height: 44)
                    .clipShape(.rect(cornerRadius: 8))
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text("\(info.name) · \(unit.star)星")
                            .font(.system(.subheadline, design: .serif, weight: .black))
                            .foregroundStyle(Ink.inkDark)
                        Text(info.skill)
                            .font(.caption2.bold())
                            .foregroundStyle(Ink.paper)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background { NineSliceBox(kind: .tagVermilion) }
                    }
                    Text(info.effect)
                        .font(.caption)
                        .foregroundStyle(Ink.inkSub)
                        .lineLimit(2)
                }
            }
            AdaptiveColumns(gap: 8) {
                Button {
                    inspect = unit.hero
                } label: {
                    Text("详情").frame(maxWidth: .infinity)
                }
                .buttonStyle(PressedButton(accented: false, wood: true))

                if !practice && isDeployed {
                    Button {
                        store.bench(unit.id)
                        picked = nil
                    } label: {
                        Text("下阵").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PressedButton(accented: false))
                }
                if !practice && store.save.units.count > 1 {
                    Button {
                        sellCandidate = unit
                    } label: {
                        Text("遣散 +\(store.sellValue(for: unit))").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PressedButton(accented: true))
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .gameCard(.cardActive)
    }

    @ViewBuilder
    private var synergyStrip: some View {
        let heroes = Set(formation.compactMap { $0?.hero })
        let counts = Faction.allCases.map { f in (faction: f, count: heroes.filter { $0.info.faction == f }.count) }
            .filter { $0.count > 0 }
            .sorted { $0.count > $1.count }

        if !counts.isEmpty {
            VStack(alignment: .leading, spacing: 7) {
                ForEach(counts, id: \.faction) { entry in
                    let active = entry.count >= 2
                    HStack(spacing: 8) {
                        Image(entry.faction.crestAsset)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 24, height: 24)
                            .opacity(active ? 1.0 : 0.6)
                            .accessibilityHidden(true)
                        Text(entry.faction.synergy)
                            .font(.caption.bold())
                            .foregroundStyle(active ? entry.faction.color : Ink.inkSub)
                        Spacer()
                        Text(active ? "\(entry.count)/2 已激活" : "\(entry.count)/2")
                            .font(.caption2.bold().monospacedDigit())
                            .foregroundStyle(Ink.paper)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background { NineSliceBox(kind: active ? .btnSecondary : .tabInactive) }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .gameCard(counts.contains(where: { $0.count >= 2 }) ? .cardActive : .cardParchment)
        }
    }

    private func row(_ start: Int) -> some View {
        EqualColumns(gap: 7) {
            ForEach(start..<(start + 3), id: \.self) { index in
                let unit = formation.indices.contains(index) ? formation[index] : nil
                Button { chooseSlot(index, unit: unit) } label: {
                    UnitTile(hero: unit?.hero, star: unit?.star ?? 1,
                             selected: unit.map { $0.id == picked } ?? false)
                }
                .buttonStyle(.plain)
                .accessibilityHint(index < 3 ? "前排阵位" : "后排阵位")
                .contextMenu {
                    if let unit { Button("武将详情") { inspect = unit.hero } }
                }
            }
        }
    }

    private func chooseSlot(_ slot: Int, unit: Unit?) {
        guard let picked else {
            if unit != nil { GameAudio.shared.play(.tap) }
            self.picked = unit?.id
            return
        }
        if unit?.id == picked {
            self.picked = nil
            return
        }
        if practice, let origin = trial.firstIndex(where: { $0?.id == picked }) {
            GameAudio.shared.play(.tap)
            trial.swapAt(origin, slot)
        } else if !practice {
            store.place(picked, in: slot)
        }
        self.picked = nil
    }

    private var recruitment: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                SectionTitle(title: "阵前招募", detail: "三张同名自动升二星", iconName: "ico_tab_codex")
                Button {
                    store.toggleLock()
                } label: {
                    Image(systemName: store.campaign.lockShop ? "lock.fill" : "lock.open")
                }
                .buttonStyle(PressedButton(accented: false, wood: true))
                .accessibilityLabel(store.campaign.lockShop ? "解锁" : "锁定")

                Button("刷新 · 2") { store.refresh() }
                    .buttonStyle(PressedButton(accented: false))
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 7), count: 4), spacing: 7) {
                ForEach(store.campaign.shop.indices, id: \.self) { index in
                    let hero = store.campaign.shop[index]
                    let canMerge = hero.map { h in
                        store.save.units.filter { $0.hero == h && $0.star == 1 }.count == 2
                    } ?? false

                    Button {
                        store.recruit(index)
                    } label: {
                        VStack(spacing: 4) {
                            ZStack(alignment: .top) {
                                UnitTile(hero: hero, star: canMerge ? 2 : 1)
                                if canMerge {
                                    Text("可升二星")
                                        .font(.system(size: 9, weight: .black))
                                        .foregroundStyle(Ink.paper)
                                        .padding(.horizontal, 5)
                                        .padding(.vertical, 2)
                                        .background { NineSliceBox(kind: .tagVermilion) }
                                        .offset(y: -6)
                                }
                            }
                            HStack(spacing: 2) {
                                if let hero {
                                    Image("ico_coin").resizable().scaledToFit().frame(width: 13, height: 13)
                                    Text("\(hero.info.price) 铜钱")
                                        .font(.caption2.bold().monospacedDigit())
                                        .foregroundStyle(Ink.inkDark)
                                } else {
                                    Text("已招募")
                                        .font(.caption2.bold())
                                        .foregroundStyle(Ink.inkSub)
                                }
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    .disabled(hero == nil)
                    .accessibilityIdentifier("recruit-\(index)")
                    .accessibilityLabel(hero.map { "招募\($0.info.name)，\($0.info.price) 铜钱" } ?? "已招募")
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
            .gameCard(.cardParchment)
        }
    }

    private var scouting: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "敌军预告", detail: "目标：\(enemy.objective.text)（点击敌将查技能）", iconName: "ico_battle")
            VStack(spacing: 8) {
                FormationGrid { slot in
                    if let hero = enemy.enemies.first(where: { $0.slot == slot })?.hero {
                        let fakeEnemy = Fighter(id: slot, hero: hero, enemy: true, slot: slot,
                                                maxHealth: Int(Double(hero.info.hp) * enemy.strength),
                                                health: Int(Double(hero.info.hp) * enemy.strength),
                                                attack: Int(Double(hero.info.attack) * enemy.strength))
                        Button {
                            GameAudio.shared.play(.tap)
                            inspect = hero
                        } label: {
                            UnitTile(hero: hero, vital: fakeEnemy)
                        }
                        .buttonStyle(.plain)
                    } else {
                        UnitTile()
                    }
                }
            }
            .padding(14)
            .background { NineSliceBox(kind: .logBar) }

            if enemy.threats.isEmpty {
                Text("敌方按武将招牌技能自动行动，无特殊场域招式。")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(Ink.inkSub)
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .gameCard(.cardParchment)
            }

            if let terrain = enemy.terrain {
                VStack(alignment: .leading, spacing: 4) {
                    Label(terrain.title, systemImage: "mountain.2.fill")
                        .font(.subheadline.bold()).foregroundStyle(Ink.green)
                    Text(terrain.detail).font(.footnote).foregroundStyle(Ink.inkSub)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .gameCard(.cardParchment)
            }
            ForEach(enemy.threats, id: \.self) { threat in
                let sealed = threat == suppression
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Label(sealed ? "\(threat.title) · 已被分岔战果解除" : "第 \(threat.turn) 回合 · \(threat.title)",
                              systemImage: sealed ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
                            .font(.system(.subheadline, design: .serif, weight: .black))
                            .foregroundStyle(sealed ? Ink.green : Ink.paper)
                        Spacer()
                        Text(sealed ? "已封锁" : "警戒中")
                            .font(.caption2.bold())
                            .foregroundStyle(Ink.paper)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background { NineSliceBox(kind: sealed ? .btnSecondary : .tagVermilion) }
                    }
                    Text(threat.detail)
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(sealed ? Ink.inkSub : Ink.paper.opacity(0.9))
                    if !sealed {
                        Text("应对建议：\(threat.counterTip)")
                            .font(.caption.bold())
                            .foregroundStyle(Ink.gold)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 15)
                .frame(maxWidth: .infinity, alignment: .leading)
                .gameCard(sealed ? .cardActive : .cardBoss)
            }
        }
    }

    private var kit: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "军令选择", detail: "任选一条，交锋开场自动执行。", iconName: "ico_scroll")
            ForEach(WarOrder.allCases) { order in
                choice(order.name, badge: order.tag, detail: order.detail, selected: store.campaign.order == order) {
                    store.setOrder(store.campaign.order == order ? nil : order)
                }
            }

            SectionTitle(title: "携带战前补给", detail: "每场最多一件，实际触发生效后才扣除库存。", iconName: "ico_bag")
                .padding(.top, 4)
            let items = Item.allCases.filter { $0.isSupply && store.save.count($0) > 0 }
            if items.isEmpty {
                Text("行囊暂无补给，可前往坊市用铜钱购置。")
                    .foregroundStyle(Ink.inkSub)
                    .font(.footnote.weight(.medium))
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .gameCard(.cardParchment)
            }
            ForEach(items) { item in
                choice("\(item.name) · \(store.save.count(item)) 件", badge: "补", detail: item.detail,
                       selected: store.campaign.supply == item, itemIcon: item) {
                    store.setSupply(store.campaign.supply == item ? nil : item)
                }
            }

            HStack(spacing: 10) {
                NavigationLink { BagView(store: store) } label: {
                    HStack(spacing: 6) {
                        Image("ico_bag").resizable().scaledToFit().frame(width: 20, height: 20)
                        Text("查看行囊")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(PressedButton(accented: false))

                NavigationLink { PresetsView(store: store) } label: {
                    HStack(spacing: 6) {
                        Image("ico_formation").resizable().scaledToFit().frame(width: 20, height: 20)
                        Text("常备编队")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(PressedButton(accented: false, wood: true))
            }
            .padding(.top, 4)
        }
    }

    private func choice(_ title: String, badge: String, detail: String, selected: Bool, itemIcon: Item? = nil, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(alignment: .center, spacing: 11) {
                if let itemIcon {
                    ItemIllustration(item: itemIcon, size: 48)
                } else {
                    Text(badge)
                        .font(.system(.subheadline, design: .serif, weight: .black))
                        .foregroundStyle(Ink.paper)
                        .frame(width: 34, height: 34)
                        .background { NineSliceBox(kind: selected ? .tagVermilion : .logBar) }
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(.subheadline, design: .serif, weight: .black))
                        .foregroundStyle(Ink.inkDark)
                    Text(detail)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(Ink.inkSub)
                }
                Spacer(minLength: 0)
                Image(systemName: selected ? "checkmark.seal.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(selected ? Ink.vermilion : Ink.inkSub.opacity(0.5))
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 17)
            .padding(.vertical, 13)
            .gameCard(selected ? .cardActive : .cardParchment)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

// MARK: - Screenshot #4 Replication: 暗金演武场大厅 (Hero Showcase + 2-Column Mode Grid)

struct DrillListView: View {
    let store: GameStore
    @Binding var battle: BattleSession?

    private struct ArenaModeMeta {
        let stage: StageID
        let tag: String
        let modeTitle: String
        let bannerAsset: String
    }

    private var featuredDrill: Encounter {
        CampaignBook.encounter(.guardDrill)
    }

    private var gridModes: [ArenaModeMeta] {
        [
            .init(stage: .timeDrill, tag: "速破", modeTitle: "龙争虎斗", bannerAsset: "arena_banner_1"),
            .init(stage: .comboDrill, tag: "奥义", modeTitle: "九州争锋", bannerAsset: "arena_banner_2"),
            .init(stage: .antidoteDrill, tag: "祛疾", modeTitle: "竞冠山河", bannerAsset: "arena_banner_3"),
            .init(stage: .wingDrill, tag: "两翼", modeTitle: "登天揽胜", bannerAsset: "arena_banner_4"),
            .init(stage: .burstDrill, tag: "破盾", modeTitle: "皇榜夺魁", bannerAsset: "arena_banner_5"),
            .init(stage: .sustainDrill, tag: "铁壁", modeTitle: "战神争霸", bannerAsset: "arena_banner_6"),
            .init(stage: .stormDrill, tag: "终试", modeTitle: "雷火齐发", bannerAsset: "arena_banner_1")
        ]
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 12) {
                // Top Player Status Bar (Matching Screenshot #4 HUD)
                arenaTopHUD

                // Hero Showcase Header + Featured Arena Card (Matching Screenshot #4 Top Section)
                HStack(alignment: .bottom, spacing: 10) {
                    // Left 3D Chibi Hero Showcase
                    ZStack(alignment: .bottom) {
                        Portrait(hero: .lvbu)
                            .frame(width: 112, height: 132)
                            .clipShape(.rect(cornerRadius: 12))
                            .overlay {
                                Image("frame_rarity_sp")
                                    .resizable()
                                    .interpolation(.high)
                            }
                            .shadow(color: Ink.vermilion.opacity(0.55), radius: 12, y: 4)

                        Text("S+ 圣灵主将")
                            .font(.system(size: 9, weight: .black))
                            .foregroundStyle(Ink.gold)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background { NineSliceBox(kind: .tagVermilion) }
                            .offset(y: 6)
                    }
                    .padding(.bottom, 4)

                    VStack(alignment: .trailing, spacing: 8) {
                        HStack(spacing: 6) {
                            Spacer(minLength: 0)
                            Text("演武场")
                                .font(.system(size: 30, weight: .black, design: .serif))
                                .foregroundStyle(
                                    LinearGradient(colors: [Color(red: 1.0, green: 0.94, blue: 0.68), Ink.gold, Color(red: 0.92, green: 0.54, blue: 0.14)],
                                                   startPoint: .top, endPoint: .bottom)
                                )
                                .shadow(color: .black.opacity(0.8), radius: 5, y: 2)
                        }

                        // Featured Arena Card ("竞技场" slot from Screenshot #4)
                        let fCleared = store.save.clears.contains(featuredDrill.id)
                        NavigationLink {
                            PreparationView(store: store, stage: featuredDrill.id, present: { battle = $0 })
                        } label: {
                            HStack(spacing: 10) {
                                Image("ico_battle")
                                    .resizable().scaledToFit().frame(width: 34, height: 34)
                                VStack(alignment: .leading, spacing: 3) {
                                    HStack {
                                        Text("竞技演武")
                                            .font(.system(.subheadline, design: .serif, weight: .black))
                                            .foregroundStyle(Ink.gold)
                                        Spacer()
                                        Text(fCleared ? "已通关" : "+\(featuredDrill.reward)币")
                                            .font(.system(size: 10, weight: .bold))
                                            .foregroundStyle(Ink.paper)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background { NineSliceBox(kind: fCleared ? .btnSecondary : .tagVermilion) }
                                    }
                                    Text("\(featuredDrill.name) · 护后排兵法试炼")
                                        .font(.caption2.bold())
                                        .foregroundStyle(Ink.paper.opacity(0.88))
                                        .lineLimit(1)
                                }
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background { NineSliceBox(kind: .cardBoss) }
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier(featuredDrill.id.rawValue)
                    }
                }

                // Progress Summary Strip (Matching "我的排名 / 防守战力" bar in Screenshot #4)
                HStack(spacing: 12) {
                    Text("演武进度：\(store.save.progress(.drills)) / \(CampaignBook.drills.count)")
                        .font(.caption.bold().monospacedDigit())
                        .foregroundStyle(Ink.gold)
                    Spacer()
                    Text("防守战力：\(store.save.teamPower)")
                        .font(.caption.bold().monospacedDigit())
                        .foregroundStyle(Ink.paper)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background { NineSliceBox(kind: .logBar) }

                // 2-Column Ornate Dark-Gold Mode Grid (Matching Screenshot #4 6-card grid!)
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                    ForEach(gridModes, id: \.stage) { mode in
                        arenaModeCard(mode)
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 10)
            .padding(.bottom, 22)
        }
        .inkPage(backdrop: .arenaHall)
        .navigationTitle("演武场")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            GameNavTitle(title: "演武场")
            WalletToolbar(value: store.save.coins)
        }
    }

    private var arenaTopHUD: some View {
        HStack(spacing: 8) {
            Portrait(hero: store.save.equipped.compactMap { $0 }.first?.hero ?? .guanyu)
                .frame(width: 34, height: 34)
                .clipShape(.rect(cornerRadius: 7))
                .overlay(RoundedRectangle(cornerRadius: 7).stroke(Ink.gold, lineWidth: 1.5))

            VStack(alignment: .leading, spacing: 1) {
                Text("超凡主公 · Lv.\(max(1, store.save.clears.count + 1))")
                    .font(.caption2.bold())
                    .foregroundStyle(Ink.paper)
                HStack(spacing: 4) {
                    Image("ico_battle").resizable().scaledToFit().frame(width: 11, height: 11)
                    Text("战力 \(store.save.teamPower)")
                        .font(.system(size: 10, weight: .black, design: .rounded))
                        .foregroundStyle(Ink.gold)
                }
            }
            Spacer()
            HStack(spacing: 4) {
                Image("ico_coin").resizable().scaledToFit().frame(width: 14, height: 14)
                Text("千抽余 \(store.save.coins) 次")
                    .font(.caption2.bold().monospacedDigit())
                    .foregroundStyle(Ink.gold)
            }
            .padding(.horizontal, 9)
            .padding(.vertical, 5)
            .background { NineSliceBox(kind: .tagVermilion) }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background { NineSliceBox(kind: .logBar) }
    }

    private func arenaModeCard(_ mode: ArenaModeMeta) -> some View {
        let enc = CampaignBook.encounter(mode.stage)
        let cleared = store.save.clears.contains(mode.stage)
        return NavigationLink {
            PreparationView(store: store, stage: mode.stage, present: { battle = $0 })
        } label: {
            VStack(spacing: 0) {
                // Top Visual Banner with Mode Title & Tag Badge
                ZStack(alignment: .topLeading) {
                    Image(mode.bannerAsset)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 82)
                        .frame(maxWidth: .infinity)
                        .clipped()

                    LinearGradient(
                        colors: [Color.black.opacity(0.25), .clear, Color.black.opacity(0.86)],
                        startPoint: .top, endPoint: .bottom
                    )

                    HStack {
                        Text(mode.tag)
                            .font(.system(size: 9, weight: .black))
                            .foregroundStyle(Ink.gold)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background { NineSliceBox(kind: .tagVermilion) }
                        Spacer()
                        if cleared {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.caption)
                                .foregroundStyle(Ink.jadeBright)
                        }
                    }
                    .padding(6)

                    VStack {
                        Spacer()
                        HStack {
                            Text(mode.modeTitle)
                                .font(.system(.subheadline, design: .serif, weight: .black))
                                .foregroundStyle(Ink.gold)
                                .shadow(color: .black, radius: 3, y: 1)
                            Spacer()
                            Text(enc.name)
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(Ink.paper)
                        }
                        .padding(.horizontal, 8)
                        .padding(.bottom, 5)
                    }
                }
                .clipShape(.rect(cornerRadius: 8))

                // Bottom Reward & Objective Bar (padded clear of ornate boss-frame corner flourishes!)
                HStack(spacing: 4) {
                    Text(cleared ? "已首通" : "主要产出")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(Ink.muted)
                    Spacer()
                    Image("ico_coin").resizable().scaledToFit().frame(width: 13, height: 13)
                    Text("+\(enc.reward)")
                        .font(.caption2.bold().monospacedDigit())
                        .foregroundStyle(Ink.gold)
                    Image("ico_scroll").resizable().scaledToFit().frame(width: 13, height: 13)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
            }
            .padding(8)
            .background { NineSliceBox(kind: .cardBoss) }
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(mode.stage.rawValue)
    }
}

struct ImageSystemBadge: View {
    let symbol: String
    var body: some View {
        Image(systemName: symbol).font(.title3.weight(.semibold)).foregroundStyle(Ink.vermilion)
            .frame(width: 37, height: 37).accessibilityHidden(true)
    }
}
