<div align="center">
  <img width="144" height="144" src="assets/images/logo/logo.png" alt="PiliPlus MIUIX Logo" />
  <h1>PiliPlus MIUIX</h1>
  <p><strong>极简 iOS × 类 MIUIX 风格的第三方 Bilibili Flutter 客户端（支持独立包名共存）</strong></p>

  <p>
    简体中文 · <a href="README.en.md">English</a>
  </p>

  <p>
    <a href="https://github.com/revolutionaryA/PiliPlus-MIUIX/releases">
      <img src="https://img.shields.io/github/v/release/revolutionaryA/PiliPlus-MIUIX?label=Release&color=007AFF" alt="Release" />
    </a>
    <img src="https://img.shields.io/badge/Package-io.piliplus.miuix-34C759" alt="Package ID" />
    <img src="https://img.shields.io/github/stars/revolutionaryA/PiliPlus-MIUIX?color=5856D6" alt="Stars" />
    <img src="https://img.shields.io/badge/Flutter-3.50.3-02569B?logo=flutter" alt="Flutter 3.50.3" />
  </p>
</div>

---

## 简介

**PiliPlus MIUIX** 基于 [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus) 全面重构视觉语言、设置体系与手势交互：在完整保留原生播放、弹幕、评论、动态、缓存与深度自定义能力的前提下，融合 **iOS 现代极简交互哲学（长按毛玻璃菜单、视觉直选、极少常驻控件）** 与 **MIUIX 连续超椭圆曲线及液态毛玻璃质感**，让界面清爽克制、上手直觉。

### 设计亮点

- **同步上游最新修复 + 独立包名共存（`io.piliplus.miuix`）**
  - 已合并上游 [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus) 最新修复（含播放状态变更刷新悬浮层、UGC 分P 面板排序、SC Key 恢复与桌面端小窗修复）。
  - 采用独立 `applicationId`（`io.piliplus.miuix`）与独立 `DocumentsProvider` 权限标识，可直接与原版 PiliPlus 或其他构建**同机共存安装**，数据互不冲突。
- **真正紧凑克制的 iOS × MIUIX 空间密度**
  - 浅色通透分组画布（`#F2F2F7` / `#FFFFFF`）与 OLED 深色画布（`#000000` / `#1C1C1E`，纯黑 `#121214`），搭配 `0.5dp` 极细分割线、GPU 加速连续超椭圆圆角（`RoundedSuperellipseBorder`）及悬浮底栏 / 菜单的 **液态毛玻璃（Liquid Glass）**。
  - 彻底压缩冗余留白：紧凑 `44dp` 单行设置行高、单行右对齐取值（隐藏多余静态说明文字与长段脚注）、一级紧凑大标题（`78dp`）+ 二级居中顶栏（`44dp`），首屏干净利落、无首帧遮挡。
- **融入交互的极简操作体验（极少常驻按钮）**
  - **首页与视频卡片**：合并首页独立消息铃铛至头像未读红点（**长按头像直达无痕/主题/账号/消息/设置**）；竖版视频卡片将播放量与时长融入封面底部渐变，封面下方仅留标题与「UP主 · 时间」，**长按（桌面右键）任意卡片呼出带封面预览的毛玻璃菜单**。
  - **无框播放器与极简控制面板**：竖屏播放器顶栏仅留两枚轻盈白色图标（画中画 + `•••`），底栏仅留播放/时间/倍速（**长按一键恢复 1.0X**）/全屏；视频详情页互动条取消厚重外框，仅留 4 枚清爽图标（**长按点赞一键三连、长按收藏快速收藏、长按分享呼出离线缓存/稍后再看/听音频/保存封面/不喜欢**）；播放控制面板移除冗余标题栏与关闭键，仅留顶部拖拽条与两层卡片切换。
  - **精简「我的」页**：移除重复 `•••` 胶囊与多余边框，点击或长按个人卡片/设置键即可优雅触发账号与快捷面板。
- **大刀阔斧精简后的 ~65 项高价值设置**
  - 主动剔除百余项低频极客开关与冗余说明，仅保留日常真正有用的核心控制项，按 **5 大模块**规整排列，绝大部分一屏直达，顶部支持全量即时搜索。

---

## 设置架构一览（5 大精简模块）

| 一级模块 | 页面直接呈现（44dp 单行 iOS 列表） | 二级子页（按需收纳） |
| :--- | :--- | :--- |
| **外观与显示** | 顶部无文字三联小屏外观预览 & 主题色点直选、纯黑深色模式、播放页深色、字体与字号、界面缩放、屏幕刷新率、图片清晰度；启动页、首页频道、底部导航栏、悬浮底栏、滚动隐藏顶/底栏 | **布局与大屏**（横屏适配、侧边栏、我的页模块、动态瀑布流、窗口/托盘） |
| **播放与画质** | Wi-Fi / 流量默认画质、Wi-Fi 音质、免登录 1080P；自动播放、默认倍速、播完后动作、全屏方向、自动全屏、后台播放、退回桌面画中画、双击快进退、左右滑调亮/音量、自动字幕、迷你进度条 | **解码与线路**（硬解开关与模式、首选解码、超分辨率、CDN 线路与测速、直播画质） |
| **弹幕与互动** | 默认开启弹幕、点击弹幕、会员彩色弹幕、合并弹幕、弹幕行高；评论与楼中楼排序、评论折叠行数、默认动态分类、检查未读动态 | 无（一屏直达） |
| **内容净化** | 自动跳过广告片段（空降助手）、自动跳过番剧片头/片尾、AI 视频总结；推荐内容来源、屏蔽带货评论/动态、黑名单管理 | **关键词屏蔽**（标题 / 分区 / 评论 / 动态关键词过滤） |
| **通用** | 触感反馈、手势侧滑返回、一键快速收藏、系统浏览器打开链接、静默存图；搜索建议/历史、最大缓存、缓存路径、代理与检查更新 | 无（一屏直达） |

此外在设置首页同屏提供 **WebDAV 备份**、**切换账号 / 退出登录** 以及 **关于（缓存清理与配置导入导出）** 入口。

---

## 下载安装

前往 [Releases](https://github.com/revolutionaryA/PiliPlus-MIUIX/releases) 下载最新版本，或直接获取 `arm64-v8a` 安装包：

- **Android (`arm64-v8a`, 包名 `io.piliplus.miuix`)**：[PiliPlus_miuix_2.2.1_arm64-v8a.apk](https://github.com/revolutionaryA/PiliPlus-MIUIX/raw/apk-release/PiliPlus_miuix_2.2.1_arm64-v8a.apk)
- **SHA-256 校验**：[SHA256SUMS.txt](https://github.com/revolutionaryA/PiliPlus-MIUIX/blob/apk-release/SHA256SUMS.txt)

> **共存提示**：本包采用独立包名 `io.piliplus.miuix`，可直接与原版 `com.example.piliplus` 等其他 PiliPlus 构建同时安装使用。

---

## 本地构建指南

### 环境要求

- **Flutter**：`3.50.3`（Dart `3.14.x`，与 `.fvmrc` / `pubspec.yaml` 一致）
- **Java**：OpenJDK `21`
- **Android SDK**：`compileSdk 37`、`build-tools 37.0.0`、`NDK 28.2.13676358`

### 构建步骤

```bash
# 1. 克隆仓库
git clone https://github.com/revolutionaryA/PiliPlus-MIUIX.git
cd PiliPlus-MIUIX

# 2. 应用 Flutter SDK 与 material_ui 补丁（需 pwsh 或按脚本手动执行）
pwsh lib/scripts/patch.ps1 android

# 3. 静态分析与 MIUIX 组件测试
dart analyze
flutter test test/miuix_ui_test.dart

# 4. 构建 Android Release APK（--no-pub 以保留 material_ui 补丁）
flutter build apk --release --target-platform android-arm64 --split-per-abi --no-pub
```

产物位于 `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`。

---

## 声明与致谢

本项目仅用于个人学习与技术交流，请于下载后 24 小时内删除。所有接口均来自公开渠道，不提供任何破解或侵权内容。

致敬以下开源项目与作者：

- 上游主项目：[bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- 早期上游与原作者：[orz12/PiliPalaX](https://github.com/orz12/PiliPalaX) · [guozhigq/pilipala](https://github.com/guozhigq/pilipala)
- MIUIX 设计与 Flutter 组件移植：[compose-miuix-ui/miuix](https://github.com/compose-miuix-ui/miuix) · [ChuxinNeko/flutter_miuix](https://github.com/ChuxinNeko/flutter_miuix)
- 播放器与基础库：[media-kit](https://github.com/media-kit/media-kit) · [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect) · [dio](https://pub.dev/packages/dio)
