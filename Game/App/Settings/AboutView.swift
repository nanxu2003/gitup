import SwiftUI

struct AboutView: View {
    var body: some View {
        SettingsContent(title: "关于我们") {
            SettingsCard(title: "超凡三国", icon: "ico_tab_adventure") {
                Text(GameRelease().label)
                    .font(.footnote.bold())
                    .foregroundStyle(Ink.green)
                SettingsParagraph("《超凡三国》是一款千抽圣灵武将卡牌题材的离线策略手游。玩家开局获赠千枚铜钱畅享十连点将，招募 3D 潮玩名将、安排站位、选择军令与补给。")
            }
            SettingsCard(title: "游戏内容", icon: "ico_battle") {
                SettingsParagraph("全游包含 12 大战役章节共 72 关主线剧情与 8 场固定阵容演武（共计 80 关）。每章分岔胜利会解除章末首领的一项阵术，还可接取军务委托、收集武将和战旗。")
                SettingsParagraph("人物、对话和战斗规则经过游戏化演绎，部分情节为虚构。")
            }
            SettingsCard(title: "制作说明", icon: "ico_scroll") {
                SettingsParagraph("游戏使用 SwiftUI 制作。场景、武将头像与部分界面图像使用生成式图像工具制作，并经过裁切、配色和界面适配。")
                NavigationLink("编写反馈", value: SettingsPage.feedback)
                    .buttonStyle(PressedButton(accented: false))
            }
        }
    }
}
