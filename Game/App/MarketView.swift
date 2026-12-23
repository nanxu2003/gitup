import SwiftUI

struct MarketView: View {
    let store: GameStore
    @State private var purchase: Item?
    @State private var showingSupplies = true

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 15) {
                RibbonBannerTitle(title: "军需坊市")
                AdaptiveColumns(gap: 8) {
                    NavigationLink {
                        BagView(store: store)
                    } label: {
                        HubLinkLabel(title: "行囊", detail: "携带补给与换旗", icon: "ico_bag")
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("open-bag")
                    NavigationLink {
                        WorkshopView(store: store)
                    } label: {
                        HubLinkLabel(title: "补给工坊", detail: "补给改制", icon: "item-drum")
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("open-workshop")
                }

                GameSegmentControl(options: [("战前补给", true), ("统帅战旗", false)], selection: $showingSupplies)
                ForEach(Item.allCases.filter { $0.price != nil && $0.isSupply == showingSupplies }) { item in
                    shelfCard(for: item)
                }
            }
            .scenePadding()
            .padding(.bottom, 16)
        }
        .inkPage(backdrop: .hall)
        .navigationTitle("坊市")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            GameNavTitle(title: "坊市")
            WalletToolbar(value: store.save.coins)
        }
        .sheet(item: $purchase) { item in
            PurchaseSheet(store: store, item: item)
        }
    }

    private func shelfCard(for item: Item) -> some View {
        let owned = store.save.count(item)
        let unlocked = store.itemUnlocked(item)
        let sold = !item.isSupply && owned > 0
        let lockReason = item.prerequisite.map { "通关\(CampaignBook.encounter($0).name)后开放" }
        return Button {
            GameAudio.shared.play(.tap)
            purchase = item
        } label: {
            ItemRow(item: item,
                    secondary: "持有 \(owned)",
                    action: sold ? "已拥有" : unlocked ? "\(item.price ?? 0) 铜钱" : "待解锁",
                    cardKind: !unlocked ? .cardLocked : (sold ? .cardParchment : .cardActive),
                    locked: !unlocked, availability: unlocked ? nil : lockReason)
        }
        .buttonStyle(.plain)
        .disabled(sold || !unlocked)
        .accessibilityIdentifier("buy-\(item.rawValue)")
    }

}

struct PurchaseSheet: View {
    let store: GameStore
    let item: Item
    @Environment(\.dismiss) private var dismiss
    @State private var quantity = 1

    private var cost: Int { (item.price ?? 0) * quantity }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    ItemRow(item: item, secondary: "当前持有 \(store.save.count(item))",
                            action: "单价 \(item.price ?? 0)", cardKind: .cardActive)
                    if item.isSupply {
                        Stepper("购买数量 \(quantity)", value: $quantity, in: 1...5)
                            .font(.subheadline.bold().monospacedDigit())
                            .foregroundStyle(Ink.inkDark)
                            .padding(.horizontal, 16)
                            .gameCard(.cardParchment)
                            .accessibilityIdentifier("purchase-quantity")
                    }
                    if item.price != nil {
                        Grid(alignment: .leading, horizontalSpacing: 14, verticalSpacing: 8) {
                            GridRow {
                                Text("当前铜钱")
                                Text(store.save.coins.formatted()).gridColumnAlignment(.trailing)
                            }
                            GridRow {
                                Text("购买花费")
                                Text(cost.formatted())
                            }
                            GridRow {
                                Text("购买后余额")
                                Text(store.save.coins >= cost ? (store.save.coins - cost).formatted() : "铜钱不足")
                            }
                        }
                        .font(.subheadline.bold().monospacedDigit())
                        .foregroundStyle(Ink.inkDark)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .gameCard(.cardParchment)

                        if store.save.coins < cost {
                            Text("还差 \(cost - store.save.coins) 枚铜钱。")
                                .font(.footnote.weight(.medium))
                                .foregroundStyle(Ink.vermilion)
                        }
                    }
                }
                .scenePadding()
            }
            .safeAreaInset(edge: .bottom) {
                if item.price != nil {
                    Button {
                        if store.buy(item, quantity: quantity) { dismiss() }
                    } label: {
                        Label("确认购买", systemImage: "cart.fill").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PressedButton(accented: true))
                    .disabled(store.save.coins < cost || store.save.pending != nil)
                    .accessibilityIdentifier("confirm-purchase")
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Ink.ground)
                }
            }
            .inkPage(backdrop: .hall)
            .navigationTitle("确认购买")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                GameNavTitle(title: "确认购买")
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }.foregroundStyle(Ink.vermilion)
                }
            }
            .presentationDetents([.medium, .large])
        }
    }

}

struct BagView: View {
    let store: GameStore
    @State private var supplies = true

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 15) {
                // Active Loadout Showcase (Equipped Supply + War Banner)
                loadoutShowcase

                GameSegmentControl(
                    options: [("战前补给", true), ("战旗外观", false)],
                    selection: $supplies
                )

                let ownedItems = Item.allCases.filter { store.save.count($0) > 0 && $0.isSupply == supplies }
                let unownedItems = Item.allCases.filter { store.save.count($0) == 0 && $0.isSupply == supplies }

                if ownedItems.isEmpty {
                    VStack(spacing: 8) {
                        Image("ico_bag").resizable().scaledToFit().frame(width: 48, height: 48).opacity(0.65)
                        Text(supplies ? "暂无已购补给" : "暂无已获战旗")
                            .font(.system(.headline, design: .serif, weight: .black))
                            .foregroundStyle(Ink.inkDark)
                        Text("可在坊市购置，或从战斗首通与战功成就中直接获得。")
                            .font(.caption)
                            .foregroundStyle(Ink.inkSub)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(22)
                    .gameCard(.cardParchment)
                } else {
                    SectionTitle(title: supplies ? "已持有补给" : "已收藏战旗", iconName: "ico_bag")
                    ForEach(ownedItems) { item in
                        if supplies {
                            let carried = store.campaign.supply == item
                            Button {
                                store.setSupply(carried ? nil : item)
                            } label: {
                                ItemRow(item: item, secondary: "持有 \(store.save.count(item))",
                                        action: carried ? "已携带" : "带往备战",
                                        cardKind: carried ? .cardActive : .cardParchment)
                            }
                            .buttonStyle(.plain)
                            .disabled(store.save.pending != nil)
                        } else {
                            let equipped = store.save.flag == item
                            Button {
                                store.wear(equipped ? nil : item)
                            } label: {
                                ItemRow(item: item, secondary: "统帅战旗",
                                        action: equipped ? "已装备" : "装备",
                                        cardKind: equipped ? .cardActive : .cardParchment)
                            }
                            .buttonStyle(.plain)
                            .disabled(store.save.pending != nil)
                        }
                    }
                }

                if !unownedItems.isEmpty {
                    SectionTitle(title: supplies ? "待收集补给" : "待收集战旗", iconName: "ico_scroll")
                        .padding(.top, 6)
                    ForEach(unownedItems) { item in
                        let hint = item.price.map { "坊市 \($0) 铜钱" } ?? "「十二营归一」成就奖励"
                        ItemRow(item: item, secondary: hint, action: "未持有",
                                cardKind: .cardLocked, darkText: true, locked: true)
                    }
                }
            }
            .scenePadding()
        }
        .inkPage(backdrop: .hall)
        .navigationTitle("行囊")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            GameNavTitle(title: "行囊")
            WalletToolbar(value: store.save.coins)
        }
    }

    private var loadoutShowcase: some View {
        AdaptiveColumns(gap: 10) {
            loadoutSlot(
                title: "出征补给",
                item: store.campaign.supply,
                emptyText: "未携带"
            ) {
                store.setSupply(nil)
            }
            loadoutSlot(
                title: "高悬战旗",
                item: store.save.flag,
                emptyText: "默认军旗"
            ) {
                store.wear(nil)
            }
        }
        .padding(14)
        .gameCard(.cardBoss)
    }

    private func loadoutSlot(title: String, item: Item?, emptyText: String, onClear: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .center, spacing: 7) {
                if let item {
                    ItemIllustration(item: item, size: 38)
                } else {
                    Image("ui_slot_empty")
                        .resizable().scaledToFit()
                        .frame(width: 38, height: 38)
                        .accessibilityHidden(true)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.caption.bold())
                        .foregroundStyle(Ink.muted)
                    Text(item?.name ?? emptyText)
                        .font(.system(.subheadline, design: .serif, weight: .black))
                        .foregroundStyle(item != nil ? Ink.gold : Ink.paper.opacity(0.75))
                }
            }
            if item != nil {
                Button(action: onClear) {
                    Text("卸下")
                        .font(.caption.bold())
                        .foregroundStyle(Ink.jadeBright)
                        .frame(minWidth: 44, minHeight: 44, alignment: .leading)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .disabled(store.save.pending != nil)
                .accessibilityLabel("卸下\(title)")
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background { NineSliceBox(kind: .logBar) }
    }
}

struct ItemRow: View {
    let item: Item
    let secondary: String
    let action: String
    var cardKind: NineSliceKind = .cardParchment
    var darkText: Bool = true
    var locked: Bool = false

    var availability: String? = nil
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .trailing, spacing: 10))
            : AnyLayout(HStackLayout(alignment: .center, spacing: 10))
        layout {
            HStack(alignment: .top, spacing: 10) {
                ItemIllustration(item: item, size: 54)
                    .saturation(locked ? 0.35 : 1.0)
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.name)
                        .font(.system(.headline, design: .serif, weight: .black))
                        .foregroundStyle(locked ? Ink.paper.opacity(0.70) : (darkText ? Ink.inkDark : Ink.paper))
                    Text(item.detail)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(locked ? Ink.muted.opacity(0.78) : (darkText ? Ink.inkSub : Ink.paper.opacity(0.84)))
                    Text(secondary)
                        .font(.caption2.bold())
                        .foregroundStyle(locked ? Ink.muted.opacity(0.72) : (darkText ? Ink.green : Ink.gold))
                    if let availability {
                        Text(availability)
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(Ink.gold.opacity(0.82))
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Text(action)
                .font(.caption.bold().monospacedDigit())
                .foregroundStyle(Ink.paper)
                .multilineTextAlignment(.center)
                .frame(width: typeSize.isAccessibilitySize ? nil : 80)
                .frame(minHeight: 34)
                .padding(.horizontal, typeSize.isAccessibilitySize ? 12 : 0)
                .padding(.vertical, 2)
                .background { NineSliceBox(kind: locked ? .tabInactive : (darkText ? .tagVermilion : .logBar)) }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
        .frame(maxWidth: .infinity, alignment: .leading)
        .gameCard(cardKind)
        .accessibilityElement(children: .combine)
    }
}
