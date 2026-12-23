import SwiftUI

struct PrivacyPolicyView: View {
    var body: some View {
        SettingsContent(title: "隐私协议") {
            SettingsCard(title: "本机保存的数据", icon: "ico_bag") {
                SettingsParagraph("关卡与委托进度、武将与编队、铜钱、战绩、行囊，以及音效和触觉偏好保存在设备上，用于继续游戏和记住设置。你主动保存的反馈草稿也存放在本机。")
            }
            SettingsCard(title: "网络与权限", icon: "item-ward") {
                SettingsParagraph("游戏可离线运行，无需注册或登录。当前版本没有联网统计、广告、云同步或反馈上传功能，也不会请求定位、相机、麦克风或通讯录权限。")
            }
            SettingsCard(title: "复制、分享与清除", icon: "ico_scroll") {
                SettingsParagraph("你可以主动复制或通过系统分享面板导出反馈。导出内容包括你填写的文字、所选分类和应用版本。是否发送、使用哪个应用、发送给谁，由你在系统面板中选择。分享后，接收方按其规则处理内容。")
                SettingsParagraph("本地数据会保留到你清除相应内容或移除应用数据。你可在「反馈和建议」清除草稿。删除应用会移除该应用在设备上的本地数据，系统备份和已导出的副本需另行管理。")
                NavigationLink("管理反馈草稿", value: SettingsPage.feedback)
                    .buttonStyle(PressedButton(accented: false))
            }
        }
    }
}
