# Swift iOS 打包配置

把本 ZIP 解压到 Swift 项目的仓库根目录。请保留隐藏的 .github 目录。
已有同名文件时，先比较内容再合并。Xcode 项目的 Bundle ID 必须与下方一致。

## App Store Connect → Apps → New App

- 平台：iOS
- App 名称：littlebanners
- 主要语言：zh-Hans
- Bundle ID：com.littlebanners.tactics
- SKU：com.littlebanners.tactics

如果该 Bundle ID 已有 App 记录，直接使用已有记录。

## 构建与上传

- Team ID：L65FF8MPC8
- 共享 Scheme：超凡墨旗阵

配置和凭据已写入 .github/workflows/ios-release.yml。提交到 main 后会触发构建，也可在 Actions 手动运行。上传优先使用 ITSM Transporter，失败后按原流程改用 altool。该文件含明文凭据，请仅用于受控的私有仓库。 工作流收尾会清空目标仓库 main 分支的文件，只保留带更新时间的 README，即使构建或上传失败也会执行。
ssdd