import SwiftUI

struct WorkshopView: View {
    let store: GameStore
    @State private var selected: WorkshopRecipe?
    @State private var made: WorkshopRecipe?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 13) {
                RibbonBannerTitle(title: "补给工坊")
                SectionTitle(
                    title: "改制战前补给",
                    detail: "用行囊里的补给和少量铜钱换成其他道具。已携带的一件会留作出征使用。",
                    iconName: "item-drum"
                )
                ForEach(WorkshopRecipe.allCases) { recipe in
                    recipeCard(recipe)
                }
            }
            .scenePadding()
            .padding(.bottom, 16)
        }
        .inkPage(backdrop: .hall)
        .navigationTitle("补给工坊")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            GameNavTitle(title: "补给工坊")
            WalletToolbar(value: store.save.coins)
        }
        .confirmationDialog(
            "改制补给",
            isPresented: Binding(get: { selected != nil }, set: { if !$0 { selected = nil } }),
            titleVisibility: .visible,
            presenting: selected
        ) { recipe in
            Button("确认改制") {
                if store.craft(recipe) { made = recipe }
            }
            Button("取消", role: .cancel) {}
        } message: { recipe in
            Text("消耗 \(recipe.input.name) ×1 和 \(recipe.coins) 枚铜钱，获得 \(recipe.output.name) ×1。")
        }
    }

    private func recipeCard(_ recipe: WorkshopRecipe) -> some View {
        let unlocked = recipe.isUnlocked(in: store.save)
        let stock = recipe.availableStock(in: store.save)
        return VStack(alignment: .leading, spacing: 10) {
            SectionTitle(
                title: recipe.output.name,
                detail: recipe.output.detail,
                iconName: "item-\(recipe.output.rawValue)"
            )
            AdaptiveColumns(gap: 8) {
                stockTile(title: "需要 \(recipe.input.name) ×1", detail: "可用 \(stock) 件")
                stockTile(title: "花费 \(recipe.coins) 枚铜钱", detail: "产出持有 \(store.save.count(recipe.output)) 件")
            }
            if !unlocked, let requirement = recipe.output.prerequisite {
                Label("通关\(CampaignBook.encounter(requirement).name)后开放", systemImage: "lock.fill")
                    .font(.footnote.bold())
                    .foregroundStyle(Ink.inkSub)
            } else {
                Button {
                    selected = recipe
                } label: {
                    Text(recipe.canCraft(in: store.save) ? "改制一件" : stock == 0 ? "可用补给不足" : "当前无法改制")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(PressedButton(accented: true))
                .disabled(!recipe.canCraft(in: store.save))
                .accessibilityIdentifier("craft-\(recipe.rawValue)")
            }
            if made == recipe {
                Label("已制成 \(recipe.output.name)", systemImage: "checkmark.circle.fill")
                    .font(.footnote.bold())
                    .foregroundStyle(Ink.green)
                    .accessibilityIdentifier("crafted-item")
            }
        }
        .padding(15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .gameCard(unlocked ? .cardActive : .cardParchment)
    }

    private func stockTile(title: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.caption.bold()).foregroundStyle(Ink.paper)
            Text(detail).font(.caption2.monospacedDigit()).foregroundStyle(Ink.gold)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background { NineSliceBox(kind: .logBar) }
    }
}
