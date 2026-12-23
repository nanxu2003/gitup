import SwiftUI

struct CommissionView: View {
    let store: GameStore

    private var ledger: CommissionLedger { store.save.commissions }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                RibbonBannerTitle(title: "军务委托")
                SectionTitle(
                    title: "已交付 \(ledger.claimed.count) / \(Commission.allCases.count)",
                    detail: "每次承接一份，出征时计入进度。更换委托会保留已累积的战果。",
                    iconName: "ico_scroll"
                )
                ForEach(ChapterID.allCases) { chapter in
                    Text(chapter.name)
                        .font(.system(.headline, design: .serif, weight: .black))
                        .foregroundStyle(Ink.inkDark)
                        .padding(.top, 4)
                    ForEach(Commission.allCases.filter { $0.chapter == chapter }) { commission in
                        commissionCard(commission)
                    }
                }
            }
            .scenePadding()
            .padding(.bottom, 16)
        }
        .inkPage(backdrop: .hall)
        .navigationTitle("军务委托")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            GameNavTitle(title: "军务委托")
            WalletToolbar(value: store.save.coins)
        }
    }

    private func commissionCard(_ commission: Commission) -> some View {
        let unlocked = store.isUnlocked(commission.chapter)
        let isActive = ledger.active == commission
        let claimed = ledger.claimed.contains(commission)
        let ready = ledger.canClaim(commission)
        let count = ledger.progress(commission)
        return VStack(alignment: .leading, spacing: 9) {
            VStack(alignment: .leading, spacing: 4) {
                Text(commission.title)
                    .font(.system(.headline, design: .serif, weight: .black))
                    .foregroundStyle(Ink.inkDark)
                Text(commission.detail)
                    .font(.footnote)
                    .foregroundStyle(Ink.inkSub)
                    .fixedSize(horizontal: false, vertical: true)
            }
            GameProgressTrack(value: Double(count), total: Double(commission.target), height: 12)
                .accessibilityLabel("委托进度")
                .accessibilityValue("\(count) / \(commission.target)")
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) {
                    commissionReward(commission, count: count)
                    Spacer(minLength: 8)
                    commissionAction(commission, unlocked: unlocked, isActive: isActive, ready: ready, claimed: claimed)
                }
                VStack(alignment: .leading, spacing: 7) {
                    commissionReward(commission, count: count)
                    commissionAction(commission, unlocked: unlocked, isActive: isActive, ready: ready, claimed: claimed)
                }
            }
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 13)
        .frame(maxWidth: .infinity, alignment: .leading)
        .gameCard(ready || isActive ? .cardActive : .cardParchment)
    }

    private func commissionReward(_ commission: Commission, count: Int) -> some View {
        Text("\(count) / \(commission.target) · 铜钱 +\(commission.reward)")
            .font(.caption.bold().monospacedDigit())
            .foregroundStyle(Ink.green)
    }

    @ViewBuilder
    private func commissionAction(_ commission: Commission, unlocked: Bool, isActive: Bool, ready: Bool, claimed: Bool) -> some View {
        if claimed {
            status("已交付", icon: "checkmark.seal.fill")
        } else if !unlocked, let requirement = commission.chapter.requirement {
            status("通关\(CampaignBook.encounter(requirement).name)后开放", icon: "lock.fill")
        } else if isActive {
            status("进行中", icon: "flag.fill")
        } else {
            Button(ready ? "交付委托" : ledger.active == nil ? "接受委托" : "改接此委托") {
                if ready { store.claim(commission) }
                else { store.accept(commission) }
            }
            .buttonStyle(PressedButton(accented: ready))
            .disabled(store.save.pending != nil)
            .accessibilityIdentifier("commission-\(commission.rawValue)")
        }
    }

    private func status(_ title: String, icon: String) -> some View {
        Label(title, systemImage: icon)
            .font(.caption.bold())
            .foregroundStyle(Ink.inkSub)
            .padding(.vertical, 7)
    }
}
