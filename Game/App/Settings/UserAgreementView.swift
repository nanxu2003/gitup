import SwiftUI

struct UserAgreementView: View {
    var body: some View {
        SettingsContent(title: "用户协议") {
            SettingsCard(title: "使用本游戏", icon: "ico_scroll") {
                SettingsParagraph("本协议说明《超凡三国》的游戏规则与使用方式，适用于当前版本。你可以在设备上以个人娱乐为目的离线游玩。游戏内容包括章节冒险、千抽点将、武将招募、布阵和演武。")
            }
            SettingsCard(title: "游戏内物品", icon: "ico_coin") {
                SettingsParagraph("铜钱、武将、补给和战旗是游戏内内容。铜钱在本地游戏中获得并使用，可用于招募、坊市购物和工坊改制。游戏内物品没有现金价值，也不能在玩家之间转让或兑换。")
            }
            SettingsCard(title: "进度与版本", icon: "ico_bag") {
                SettingsParagraph("游戏会在关键操作后保存进度。重新出征会按页面提示重新建立本章阵容。系统备份、换机或卸载应用可能影响本地存档，请先查看相关操作说明。版本更新可能调整玩法、数值和关卡。")
            }
            SettingsCard(title: "内容与反馈", icon: "ico_formation") {
                SettingsParagraph("请尊重游戏和他人的合法权益。你可以通过「反馈和建议」整理问题并按需分享，分享前请检查内容并删除个人敏感信息。")
                NavigationLink("查看隐私协议", value: SettingsPage.privacy)
                    .buttonStyle(PressedButton(accented: false))
            }
        }
    }
}
