import SwiftUI

enum OwnershipFilter: String, CaseIterable {
    case all = "全部", unlocked = "已解锁", locked = "未解锁"
}

struct CodexView: View {
    let store: GameStore
    @State private var faction: Faction?
    @State private var role: Role?
    @State private var ownership = OwnershipFilter.all

    private var filtered: [HeroID] {
        HeroID.allCases.filter {
            let owned = store.save.unlocked.contains($0)
            return (faction == nil || $0.info.faction == faction) &&
                (role == nil || $0.info.role == role) &&
                (ownership == .all || (ownership == .unlocked) == owned)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .center, spacing: 10) {
                    SectionTitle(title: "武将图鉴", detail: "\(store.save.unlocked.count) / \(HeroID.allCases.count) 名已解锁", iconName: "ico_tab_codex")
                    NavigationLink {
                        PresetsView(store: store)
                    } label: {
                        HStack(spacing: 5) {
                            Image("ico_formation").resizable().scaledToFit().frame(width: 18, height: 18)
                            Text("编队")
                        }
                    }
                    .buttonStyle(PressedButton(accented: false))
                }

                GameSegmentControl(
                    options: OwnershipFilter.allCases.map { ($0.rawValue, $0) },
                    selection: $ownership
                )

                // Faction Crest Filter Row
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 7) {
                        filterChip(title: "全部阵营", active: faction == nil) { faction = nil }
                        ForEach(Faction.allCases, id: \.self) { f in
                            filterChip(title: f.rawValue, icon: f.crestAsset, active: faction == f) {
                                faction = (faction == f) ? nil : f
                            }
                        }
                    }
                }

                // Role Filter Row
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 7) {
                        filterChip(title: "全部定位", active: role == nil) { role = nil }
                        ForEach(Role.allCases, id: \.self) { r in
                            filterChip(title: r.rawValue, active: role == r) {
                                role = (role == r) ? nil : r
                            }
                        }
                    }
                }

                if filtered.isEmpty {
                    VStack(spacing: 8) {
                        Image("ico_tab_codex").resizable().scaledToFit().frame(width: 48, height: 48).opacity(0.6)
                        Text("没有符合条件的武将")
                            .font(.system(.headline, design: .serif, weight: .bold))
                            .foregroundStyle(Ink.inkDark)
                        Text("切换阵营、定位或解锁状态后再查看。")
                            .font(.caption)
                            .foregroundStyle(Ink.inkSub)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(24)
                    .gameCard(.cardParchment)
                }

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 102), spacing: 10)], spacing: 12) {
                    ForEach(filtered) { hero in
                        let owned = store.save.unlocked.contains(hero)
                        NavigationLink {
                            HeroDetailView(hero: hero, owned: owned)
                        } label: {
                            VStack(spacing: 4) {
                                SummonHeroCard(hero: hero, isNew: false, bonusCoins: 0, compact: true)
                                    .aspectRatio(0.76, contentMode: .fit)
                                    .saturation(owned ? 1.0 : 0.45)
                                    .opacity(owned ? 1.0 : 0.80)
                                    .overlay(alignment: .topTrailing) {
                                        if !owned {
                                            Image(systemName: "lock.fill")
                                                .font(.system(size: 11, weight: .black))
                                                .foregroundStyle(Ink.gold)
                                                .frame(width: 24, height: 24)
                                                .background(Ink.ground.opacity(0.92), in: Circle())
                                                .overlay(Circle().stroke(Ink.gold.opacity(0.75), lineWidth: 1.2))
                                                .padding(7)
                                                .accessibilityHidden(true)
                                        }
                                    }
                                Text("\(hero.info.faction.rawValue) · \(hero.info.role.rawValue)")
                                    .font(.caption2.bold())
                                    .foregroundStyle(hero.info.faction.color)
                            }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("\(hero.info.name)，\(hero.info.faction.rawValue)，\(hero.info.role.rawValue)，\(owned ? "已解锁" : "未解锁")")
                    }
                }
            }
            .scenePadding()
        }
        .inkPage(backdrop: .hall)
        .navigationTitle("武将")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            GameNavTitle(title: "武将")
            WalletToolbar(value: store.save.coins)
        }
    }

    private func filterChip(title: String, icon: String? = nil, active: Bool, action: @escaping () -> Void) -> some View {
        Button {
            GameAudio.shared.play(.tap)
            action()
        } label: {
            HStack(spacing: 5) {
                if let icon {
                    Image(icon).resizable().scaledToFit().frame(width: 17, height: 17)
                }
                Text(title)
                    .font(.caption.bold())
                    .foregroundStyle(Ink.paper)
                    .shadow(color: .black.opacity(0.45), radius: 1, y: 1)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background { NineSliceBox(kind: active ? .tagVermilion : .tabInactive) }
        }
        .buttonStyle(.plain)
    }
}

struct HeroDetailView: View {
    let hero: HeroID
    let owned: Bool
    @State private var previewTwoStar = false
    private var info: Hero { hero.info }
    private var mult: Double { previewTwoStar ? 1.58 : 1.0 }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Hero Showcase Portrait Banner
                ZStack(alignment: .bottomLeading) {
                    GeometryReader { proxy in
                        Portrait(hero: hero)
                            .frame(width: proxy.size.width, height: proxy.size.height)
                    }
                    LinearGradient(colors: [.clear, .clear, Ink.ground.opacity(0.92)], startPoint: .top, endPoint: .bottom)
                    VStack(alignment: .leading, spacing: 5) {
                        HStack(spacing: 7) {
                            Image(info.faction.crestAsset)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 28, height: 28)
                            Text(info.title)
                                .font(.caption.bold())
                                .foregroundStyle(Ink.paper)
                                .padding(.horizontal, 9)
                                .padding(.vertical, 3)
                                .background { NineSliceBox(kind: .tagVermilion) }
                            Text("\(info.faction.rawValue) · \(info.role.rawValue)")
                                .font(.caption.bold())
                                .foregroundStyle(Ink.gold)
                                .padding(.horizontal, 9)
                                .padding(.vertical, 3)
                                .background { NineSliceBox(kind: .logBar) }
                        }
                        Text(info.name)
                            .font(.system(.largeTitle, design: .serif, weight: .black))
                            .foregroundStyle(Ink.paper)
                            .shadow(color: .black.opacity(0.75), radius: 2, y: 1)
                        Text(info.quote)
                            .font(.footnote.italic())
                            .foregroundStyle(Ink.gold)
                    }
                    .padding(16)
                }
                .frame(height: 276)
                .clipShape(.rect(cornerRadius: 12))
                .padding(7)
                .background { NineSliceBox(kind: previewTwoStar ? .cardActive : .cardBoss) }

                // 1★ vs 2★ Combat Stats Card
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        SectionTitle(title: "战阵属性", detail: info.role.tip, iconName: "ico_battle")
                        GameSegmentControl(
                            options: [("一星", false), ("二星", true)],
                            selection: $previewTwoStar
                        )
                        .frame(width: 124)
                    }
                    statRow(label: "生命", value: Int(Double(info.hp) * mult), max: 350, color: Ink.green)
                    statRow(label: "攻击", value: Int(Double(info.attack) * mult), max: 70, color: Ink.vermilion)
                    statRow(label: "速度", value: info.speed, max: 45, color: Ink.goldDeep)
                    HStack {
                        Text("招募身价").font(.caption.bold()).foregroundStyle(Ink.inkSub)
                        Spacer()
                        HStack(spacing: 4) {
                            Image("ico_coin").resizable().scaledToFit().frame(width: 15, height: 15)
                            Text("\(info.price) 铜钱").font(.caption.bold().monospacedDigit()).foregroundStyle(Ink.inkDark)
                        }
                    }
                }
                .padding(16)
                .gameCard(.cardParchment)

                // Signature Skill Card
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("招牌技能 · \(info.skill)")
                            .font(.system(.headline, design: .serif, weight: .black))
                            .foregroundStyle(Ink.vermilion)
                        Spacer()
                        Text("3 格蓄力发动")
                            .font(.caption2.bold())
                            .foregroundStyle(Ink.paper)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background { NineSliceBox(kind: .tagVermilion) }
                    }
                    Text(info.effect)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(Ink.inkDark)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .gameCard(.cardActive)

                // Faction Synergy & Recommended Allies
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 8) {
                        Image(info.faction.crestAsset).resizable().scaledToFit().frame(width: 26, height: 26)
                        SectionTitle(title: "阵营羁绊 · \(info.faction.badgeName)", detail: "上阵两名不同的同阵营武将。\(info.faction.synergy)")
                    }
                    Divider().overlay(Ink.line)
                    Text("推荐配合搭档")
                        .font(.caption.bold())
                        .foregroundStyle(Ink.inkSub)
                    HStack(spacing: 10) {
                        ForEach(info.partners) { partner in
                            HStack(spacing: 8) {
                                Portrait(hero: partner)
                                    .frame(width: 34, height: 34)
                                    .clipShape(.rect(cornerRadius: 6))
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(partner.info.name)
                                        .font(.caption.bold())
                                        .foregroundStyle(Ink.inkDark)
                                    Text(partner.info.role.rawValue)
                                        .font(.caption2)
                                        .foregroundStyle(partner.info.faction.color)
                                }
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .gameCard(.cardActive)
                        }
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .gameCard(.cardParchment)

                // Biography & Unlock Status
                VStack(alignment: .leading, spacing: 10) {
                    SectionTitle(title: "武将列传", detail: info.story, iconName: "ico_scroll")
                    Divider().overlay(Ink.line)
                    HStack {
                        Text(owned ? "获取状态 · 已解锁" : "解锁条件")
                            .font(.caption.bold())
                            .foregroundStyle(owned ? Ink.green : Ink.vermilion)
                        Spacer()
                        Text(info.unlock)
                            .font(.caption.bold())
                            .foregroundStyle(Ink.inkDark)
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .gameCard(.cardParchment)
            }
            .scenePadding()
        }
        .inkPage(backdrop: .hall)
        .navigationTitle(info.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .toolbar { GameNavTitle(title: info.name) }
    }

    private func statRow(label: String, value: Int, max: Int, color: Color) -> some View {
        HStack(spacing: 10) {
            Text(label)
                .font(.caption.bold())
                .foregroundStyle(Ink.inkSub)
                .frame(width: 34, alignment: .leading)
            GameProgressTrack(value: Double(value), total: Double(max), tint: color, height: 13)
            Text("\(value)")
                .font(.caption.bold().monospacedDigit())
                .foregroundStyle(Ink.inkDark)
                .frame(width: 36, alignment: .trailing)
        }
    }
}
