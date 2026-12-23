import SwiftUI

struct HelpView: View {
    let store: GameStore
    @State private var expanded: Topic? = .start

    private enum Topic: String, CaseIterable, Identifiable {
        case start = "如何开始冒险"
        case arrange = "如何布阵和升星"
        case commission = "如何承接军务委托"
        case branch = "如何削弱章末首领"
        case reward = "铜钱、补给与演武奖励"
        case resume = "退出后如何继续"

        var id: Self { self }

        var detail: String {
            switch self {
            case .start:
                "在冒险页选择可出战的节点，进入备战。先看敌情与战书，再调整己方阵容。可在交锋中暂停、切换倍速或跳过演出。"
            case .arrange:
                "普通交锋优先接战前排，越后技能可以命中后排。在布阵页点武将、再点目标格即可移动或互换。三张同名一星武将会自动合成二星，出征时可套用常备编队。"
            case .commission:
                "在「功绩 › 军务委托」选一份差事。接取后，新赢得的冒险交锋才会计入，演武不计入。达到目标后返回委托页交付，领取铜钱。"
            case .branch:
                "每章第二战可选择两条分岔。赢下所选分岔便能解除章末首领的一项阵术。例如截火船能停掉赤壁列火，夺烽台则能阻止水寨增援。"
            case .reward:
                "铜钱跨章保留，招募、坊市和工坊共用余额。每场可带一件补给，实际触发后扣除。补给工坊可用闲置补给和少量铜钱改制道具。"
            case .resume:
                "交锋中途退出会保留待结算的战斗。重开应用后，在冒险页点击「继续未结算的交锋」即可从该场开头继续。"
            }
        }
    }

    var body: some View {
        SettingsContent(title: "使用帮助") {
            ForEach(Topic.allCases) { topic in
                DisclosureGroup(isExpanded: Binding(
                    get: { expanded == topic },
                    set: { expanded = $0 ? topic : nil }
                )) {
                    SettingsParagraph(topic.detail)
                        .padding(.top, 6)
                } label: {
                    Text(topic.rawValue)
                        .font(.system(.headline, design: .serif, weight: .bold))
                        .foregroundStyle(Ink.inkDark)
                        .frame(minHeight: 32, alignment: .leading)
                }
                .tint(Ink.vermilion)
                .padding(.horizontal, 15)
                .padding(.vertical, 9)
                .gameCard(.cardParchment)
            }
        }
        .onAppear {
            if !store.save.seenGuide { store.closeGuide() }
        }
    }
}
