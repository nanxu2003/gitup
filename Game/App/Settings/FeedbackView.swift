import SwiftUI
import UIKit

struct FeedbackView: View {
    @AppStorage("lb.feedbackText") private var savedText = ""
    @AppStorage("lb.feedbackTopic") private var savedTopic = ""
    @State private var text = ""
    @State private var topic: Topic = .idea
    @State private var message: String?
    @State private var clearing = false
    @State private var restored = false
    @FocusState private var editing: Bool

    private enum Topic: String, CaseIterable, Identifiable {
        case idea = "玩法建议"
        case layout = "界面问题"
        case bug = "运行异常"

        var id: Self { self }
    }

    private var trimmed: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var shareText: String {
        "《超凡三国》反馈\n\(GameRelease().label)\n\(topic.rawValue)\n\n\(trimmed)"
    }

    var body: some View {
        SettingsContent(title: "反馈和建议") {
            SettingsCard(title: "反馈分类", icon: "ico_scroll") {
                GameSegmentControl(options: Topic.allCases.map { ($0.rawValue, $0) }, selection: $topic)
            }
            SettingsCard(title: "反馈内容", icon: "ico_bag") {
                SettingsParagraph("请写上所在关卡或页面、你执行的操作，以及看到的结果。请勿填写联系方式、账号密码或其他敏感信息。")
                TextEditor(text: $text)
                    .scrollContentBackground(.hidden)
                    .foregroundStyle(Ink.inkDark)
                    .font(.body)
                    .frame(minHeight: 150)
                    .padding(6)
                    .background(Ink.panel, in: RoundedRectangle(cornerRadius: 8))
                    .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Ink.line))
                    .focused($editing)
                    .accessibilityLabel("反馈内容")
                    .accessibilityIdentifier("feedback-text")
                    .onChange(of: text) { _, value in
                        if value.count > 1000 { text = String(value.prefix(1000)) }
                        if editing { message = nil }
                    }
                HStack {
                    Text(message ?? "草稿仅保存在本机")
                        .foregroundStyle(message == nil ? Ink.inkSub : Ink.green)
                        .accessibilityIdentifier("feedback-status")
                    Spacer(minLength: 8)
                    Text("\(text.count) / 1000")
                        .monospacedDigit()
                        .foregroundStyle(Ink.inkSub)
                }
                .font(.footnote)
            }
            AdaptiveColumns(gap: 8) {
                Button {
                    savedText = trimmed
                    savedTopic = topic.rawValue
                    editing = false
                    message = "草稿已保存"
                } label: {
                    Text("保存草稿").frame(maxWidth: .infinity)
                }
                .buttonStyle(PressedButton(accented: true))
                .disabled(trimmed.isEmpty)
                .accessibilityIdentifier("save-feedback")

                Button {
                    UIPasteboard.general.string = shareText
                    editing = false
                    message = "反馈已复制"
                } label: {
                    Text("复制反馈").frame(maxWidth: .infinity)
                }
                .buttonStyle(PressedButton(accented: false))
                .disabled(trimmed.isEmpty)
            }
            ShareLink(item: shareText, subject: Text("《超凡三国》反馈")) {
                Label("分享反馈", systemImage: "square.and.arrow.up")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(PressedButton(accented: false, wood: true))
            .disabled(trimmed.isEmpty)
            SettingsParagraph("分享会打开系统面板，由你选择接收方。可分享的版本信息和正文会一同导出。")
            if !savedText.isEmpty {
                Button("清除本机草稿", role: .destructive) { clearing = true }
                    .buttonStyle(PressedButton(accented: false, wood: true))
                    .accessibilityIdentifier("clear-feedback")
                    .confirmationDialog("清除本机草稿？", isPresented: $clearing, titleVisibility: .visible) {
                        Button("清除草稿", role: .destructive) {
                            savedText = ""
                            savedTopic = ""
                            text = ""
                            topic = .idea
                            message = "本机草稿已清除"
                        }
                        Button("取消", role: .cancel) {}
                    }
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if editing {
                    Button {
                        editing = false
                    } label: {
                        Image(systemName: "keyboard.chevron.compact.down")
                            .foregroundStyle(Ink.gold)
                    }
                    .accessibilityLabel("收起键盘")
                }
            }
            .hideSharedBackgroundIfAvailable()
        }
        .onAppear {
            guard !restored else { return }
            restored = true
            text = savedText
            topic = Topic(rawValue: savedTopic) ?? .idea
        }
    }
}
