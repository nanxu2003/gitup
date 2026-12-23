import SwiftUI

struct PresetsView: View {
    let store: GameStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                RibbonBannerTitle(title: "三套常备编队")
                SectionTitle(title: "方案列表", detail: "保存常用阵型与站位，一键套入当前冒险；缺将时可直接点格选替补。", iconName: "ico_formation")

                ForEach(store.save.presets) { preset in
                    let heroes = preset.slots.compactMap { $0 }
                    let missingCount = store.missing(preset).count
                    NavigationLink {
                        PresetEditor(store: store, preset: preset)
                    } label: {
                        HStack(spacing: 12) {
                            Image("ico_formation")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 40, height: 40)
                                .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 5) {
                                HStack(spacing: 6) {
                                    Text(preset.name)
                                        .font(.system(.headline, design: .serif, weight: .black))
                                        .foregroundStyle(Ink.inkDark)
                                    if !heroes.isEmpty && missingCount > 0 {
                                        Text("缺 \(missingCount) 人")
                                            .font(.caption2.bold())
                                            .foregroundStyle(Ink.paper)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background { NineSliceBox(kind: .tagVermilion) }
                                    }
                                }
                                Text(heroes.map { $0.info.name }.joined(separator: " · ").nilIfEmpty ?? "空编队 · 点击编辑")
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(Ink.inkSub)
                                if !heroes.isEmpty {
                                    HStack(spacing: 5) {
                                        ForEach(heroes.prefix(5)) { h in
                                            Portrait(hero: h)
                                                .frame(width: 26, height: 26)
                                                .clipShape(.rect(cornerRadius: 5))
                                        }
                                    }
                                }
                            }
                            Spacer()
                            Image(systemName: "chevron.right.circle.fill")
                                .foregroundStyle(Ink.vermilion)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .gameCard(heroes.isEmpty ? .cardParchment : .cardActive)
                    }
                    .buttonStyle(.plain)
                }
            }
            .scenePadding()
        }
        .inkPage(backdrop: .hall)
        .navigationTitle("常备编队")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { GameNavTitle(title: "常备编队") }
    }
}

struct PresetEditor: View {
    let store: GameStore
    @State var preset: FormationPreset
    @State private var slot: Int?
    @State private var applied = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 15) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("编队名称")
                        .font(.caption.bold())
                        .foregroundStyle(Ink.inkSub)
                    TextField("编队名称", text: $preset.name)
                        .font(.system(.headline, design: .serif, weight: .bold))
                        .foregroundStyle(Ink.inkDark)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .gameCard(.cardParchment)
                        .accessibilityIdentifier("preset-name")
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("点击任意阵位安排武将或挑选替补")
                        .font(.caption.bold())
                        .foregroundStyle(Ink.gold)
                    FormationGrid { index in
                        let hero = preset.slots[index]
                        let isMissing = hero.map { h in !store.save.units.contains(where: { $0.hero == h }) } ?? false
                        Button {
                            GameAudio.shared.play(.tap)
                            slot = index
                        } label: {
                            ZStack(alignment: .topTrailing) {
                                UnitTile(hero: hero)
                                if isMissing {
                                    Text("缺")
                                        .font(.system(size: 10, weight: .black))
                                        .foregroundStyle(Ink.paper)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background { NineSliceBox(kind: .tagVermilion) }
                                        .padding(4)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                        .accessibilityHint(index < 3 ? "编辑前排阵位" : "编辑后排阵位")
                        .accessibilityIdentifier("preset-slot-\(index)")
                    }
                }
                .padding(14)
                .background { NineSliceBox(kind: .logBar) }

                let missing = store.missing(preset)
                if !missing.isEmpty {
                    HStack(spacing: 8) {
                        Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(Ink.vermilion)
                        Text("当前冒险缺少 \(missing.map { $0.info.name }.joined(separator: "、"))。点对应阵位可选替补。")
                            .font(.footnote.weight(.medium))
                            .foregroundStyle(Ink.inkDark)
                    }
                    .padding(13)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .gameCard(.cardActive)
                }

                Text("当前上阵上限 \(store.campaign.population) 人。套用按前排到后排填充可用武将。")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Ink.inkSub)

                AdaptiveColumns(gap: 10) {
                    Button {
                        GameAudio.shared.play(.tap)
                        preset.slots = store.save.equipped.map { $0?.hero }
                    } label: {
                        Text("使用当前阵容").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PressedButton(accented: false, wood: true))

                    Button {
                        store.updatePreset(preset)
                        if store.notice == nil { store.notice = "编队已保存。" }
                    } label: {
                        Text("保存").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PressedButton(accented: false))
                }

                Button {
                    store.apply(preset)
                    applied = store.notice == nil
                } label: {
                    Text("套用至当前冒险").frame(maxWidth: .infinity)
                }
                .buttonStyle(PressedButton(accented: true))
                .accessibilityIdentifier("apply-preset")

                if applied {
                    Label("已套用，可返回备战", systemImage: "checkmark.seal.fill")
                        .font(.subheadline.bold())
                        .foregroundStyle(Ink.green)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .gameCard(.cardParchment)
                }
            }
            .scenePadding()
        }
        .inkPage(backdrop: .hall)
        .navigationTitle("编辑编队")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { GameNavTitle(title: "编辑编队") }
        .sheet(isPresented: Binding(get: { slot != nil }, set: { if !$0 { slot = nil } })) {
            NavigationStack {
                ScrollView {
                    VStack(spacing: 10) {
                        if let slot {
                            Button {
                                GameAudio.shared.play(.tap)
                                preset.slots[slot] = nil
                                self.slot = nil
                            } label: {
                                Label("清空此阵位", systemImage: "trash")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(PressedButton(accented: false, wood: true))

                            ForEach(HeroID.allCases.filter(store.save.unlocked.contains)) { hero in
                                let recruited = store.save.units.contains(where: { $0.hero == hero })
                                Button {
                                    GameAudio.shared.play(.tap)
                                    preset.slots[slot] = hero
                                    self.slot = nil
                                } label: {
                                    HStack(spacing: 11) {
                                        Portrait(hero: hero)
                                            .frame(width: 44, height: 44)
                                            .clipShape(.rect(cornerRadius: 8))
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(hero.info.name)
                                                .font(.system(.subheadline, design: .serif, weight: .black))
                                                .foregroundStyle(Ink.inkDark)
                                            Text("\(hero.info.faction.rawValue) · \(hero.info.role.rawValue) · \(hero.info.skill)")
                                                .font(.caption)
                                                .foregroundStyle(Ink.inkSub)
                                        }
                                        Spacer()
                                        Text(recruited ? "可上阵" : "本章未招募")
                                            .font(.caption2.bold())
                                            .foregroundStyle(recruited ? Ink.green : Ink.inkSub)
                                    }
                                    .padding(12)
                                    .gameCard(recruited ? .cardActive : .cardParchment)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .scenePadding()
                }
                .inkPage(backdrop: .hall)
                .navigationTitle("选择替补")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    GameNavTitle(title: "选择替补")
                    ToolbarItem(placement: .confirmationAction) {
                        Button("完成") { slot = nil }.foregroundStyle(Ink.vermilion)
                    }
                }
            }
        }
    }
}

private extension String {
    var nilIfEmpty: String? { isEmpty ? nil : self }
}
