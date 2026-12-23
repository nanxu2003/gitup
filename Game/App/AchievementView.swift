import SwiftUI

struct AchievementView: View {
    let store: GameStore
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var filter: Filter = .all

    private enum Filter: String, CaseIterable {
        case all = "全部", ready = "可领取", ongoing = "进行中", claimed = "已领取"
    }

    private var visibleAchievements: [Achievement] {
        Achievement.allCases.filter { achievement in
            let claimed = store.save.claimed.contains(achievement)
            let ready = store.save.progress(achievement) >= achievement.target
            switch filter {
            case .all: return true
            case .ready: return ready && !claimed
            case .ongoing: return !ready && !claimed
            case .claimed: return claimed
            }
        }
    }

    private var commissionSummary: String {
        let ledger = store.save.commissions
        if ledger.unclaimedCount > 0 { return "\(ledger.unclaimedCount) 份待交付" }
        if let active = ledger.active { return "\(active.title) · \(ledger.progress(active)) / \(active.target)" }
        return "接受委托，在冒险中完成"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                RibbonBannerTitle(title: "军功战绩档案")

                chronicleSummaryCard

                NavigationLink {
                    CommissionView(store: store)
                } label: {
                    HubLinkLabel(title: "军务委托", detail: commissionSummary, icon: "ico_scroll",
                                 highlighted: store.save.commissions.unclaimedCount > 0)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("open-commissions")

                SectionTitle(title: "战功簿", detail: "\(store.save.claimed.count) / \(Achievement.allCases.count) 项已领取", iconName: "ico_tab_achieve")

                GameSegmentControl(options: Filter.allCases.map { ($0.rawValue, $0) }, selection: $filter)

                if store.save.unclaimedAchievementCount > 0 {
                    Button {
                        store.claimAllAchievements()
                    } label: {
                        Text("领取全部奖励（\(store.save.unclaimedAchievementCount) 项）")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PressedButton(accented: true))
                    .disabled(store.save.pending != nil)
                    .accessibilityIdentifier("claim-all-achievements")
                }

                if visibleAchievements.isEmpty {
                    Text(filter == .ready ? "暂无待领取奖励" : "暂无\(filter.rawValue)的成就")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(Ink.inkSub)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .gameCard(.cardParchment)
                }

                ForEach(visibleAchievements) { achievement in
                    let progress = min(store.save.progress(achievement), achievement.target)
                    let claimed = store.save.claimed.contains(achievement)
                    let ready = progress >= achievement.target

                    let rowLayout = typeSize.isAccessibilitySize
                        ? AnyLayout(VStackLayout(alignment: .trailing, spacing: 10))
                        : AnyLayout(HStackLayout(alignment: .center, spacing: 12))

                    rowLayout {
                        HStack(alignment: .top, spacing: 10) {
                            Image(claimed ? "emblem_victory" : (ready ? "ico_tab_achieve" : "ico_scroll"))
                                .resizable()
                                .scaledToFit()
                                .frame(width: 42, height: 42)
                                .opacity(claimed || ready ? 1.0 : 0.7)
                                .accessibilityHidden(true)

                            VStack(alignment: .leading, spacing: 5) {
                                Text(achievement.title)
                                    .font(.system(.headline, design: .serif, weight: .black))
                                    .foregroundStyle(Ink.inkDark)
                                Text(achievement.detail)
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(Ink.inkSub)
                                    .fixedSize(horizontal: false, vertical: true)
                                GameProgressTrack(value: Double(progress), total: Double(achievement.target),
                                                  tint: ready ? Ink.green : Ink.goldDeep, height: 12)
                                    .accessibilityLabel("成就进度")
                                    .accessibilityValue("\(progress) / \(achievement.target)")
                                Text("\(progress) / \(achievement.target) · 奖励 \(achievement.rewardLabel)")
                                    .font(.caption2.bold())
                                    .foregroundStyle(Ink.vermilion)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        if claimed && achievement.awardsTitle {
                            let active = store.save.equippedTitle == achievement
                            Button {
                                store.equipTitle(achievement)
                            } label: {
                                Text(active ? "佩戴中" : "佩戴")
                                    .font(.caption.bold())
                                    .foregroundStyle(Ink.paper)
                                    .frame(width: typeSize.isAccessibilitySize ? nil : 74)
                                    .frame(minHeight: 44)
                                    .background { NineSliceBox(kind: active ? .tabInactive : .btnSecondary) }
                            }
                            .buttonStyle(.plain)
                            .disabled(active || store.save.pending != nil)
                        } else {
                            let canClaim = ready && !claimed && store.save.pending == nil
                            Button {
                                store.claim(achievement)
                            } label: {
                                Text(claimed ? "已领取" : "领取")
                                    .font(.caption.bold())
                                    .foregroundStyle(Ink.paper.opacity(canClaim ? 1.0 : 0.78))
                                    .frame(width: typeSize.isAccessibilitySize ? nil : 74)
                                    .frame(minHeight: 44)
                                    .background { NineSliceBox(kind: canClaim ? .btnPrimary : .tabInactive) }
                            }
                            .buttonStyle(.plain)
                            .disabled(!canClaim)
                            .accessibilityIdentifier("claim-\(achievement.rawValue)")
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 15)
                    .gameCard(ready && !claimed ? .cardActive : .cardParchment)
                }

                if let last = store.save.last {
                    NavigationLink {
                        LastResultView(result: last)
                    } label: {
                        HStack(spacing: 8) {
                            Image("ico_scroll").resizable().scaledToFit().frame(width: 22, height: 22)
                            Text("查看最近战果战报")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PressedButton(accented: false, wood: true))
                }
            }
            .scenePadding()
            .padding(.bottom, 16)
        }
        .inkPage(backdrop: .hall)
        .navigationTitle("功绩")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            GameNavTitle(title: "功绩")
            WalletToolbar(value: store.save.coins)
        }
    }

    private var chronicleSummaryCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                if let title = store.save.equippedTitle {
                    Label("当前称号 · \(title.title)", systemImage: "rosette")
                        .font(.system(.subheadline, design: .serif, weight: .black))
                        .foregroundStyle(Ink.gold)
                } else {
                    Text("初入军旅 · 尚未佩戴称号")
                        .font(.system(.subheadline, design: .serif, weight: .bold))
                        .foregroundStyle(Ink.paper)
                }
                Spacer()
                if let flag = store.save.flag {
                    HStack(spacing: 4) {
                        Image("item-\(flag.rawValue)").resizable().scaledToFit().frame(width: 20, height: 20)
                        Text(flag.name).font(.caption2.bold()).foregroundStyle(Ink.gold)
                    }
                }
            }

            AdaptiveColumns(gap: 6) {
                statPill(title: "胜场", value: "\(store.save.totalBattlesWon)")
                statPill(title: "图鉴", value: "\(store.save.unlocked.count)/\(HeroID.allCases.count)")
                statPill(title: "战书", value: "\(store.save.completedMandates.count)")
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 4), spacing: 6) {
                ForEach(ChapterID.allCases) { chapter in
                    statPill(title: chapter.name, value: "\(store.save.routesCleared(in: chapter).count)/2")
                }
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .gameCard(.cardBoss)
    }

    private func statPill(title: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(.subheadline, design: .rounded, weight: .black))
                .monospacedDigit()
                .foregroundStyle(Ink.gold)
            Text(title)
                .font(.caption2.bold())
                .foregroundStyle(Ink.paper.opacity(0.85))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.vertical, 7)
        .background { NineSliceBox(kind: .logBar) }
    }
}

private struct LastResultView: View {
    let result: Settlement
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        SettlementView(result: result, close: { dismiss() })
    }
}
