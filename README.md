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

**PiliPlus MIUIX** 基于 [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus) 全面重构视觉体系、设置架构与日常操作逻辑：在完整保留原生播放、弹幕、评论、动态、缓存与深度自定义能力的前提下，融合 **MIUIX（HyperOS 连续超椭圆曲线与原生控件）** 与 **iOS 极简分组美学**，让普通用户上手即懂，同时让进阶用户依然掌控每一项参数。

### 设计亮点

- **独立包名共存（`io.piliplus.miuix`）**
  - 应用名称为 **PiliPlus MIUIX**，使用独立 `applicationId`（`io.piliplus.miuix`）与独立的 `DocumentsProvider` 权限标识，可直接与原版 PiliPlus 或其他第三方构建**同机共存安装**，数据与登录状态互不干扰。
- **极简 iOS × 类 MIUIX 视觉语言**
  - 浅色模式采用通透分组画布（`#F2F2F7` / `#FFFFFF`），深色模式采用纯正 OLED 画布（`#000000` / `#1C1C1E`，纯黑模式 `#121214`），搭配 `0.5dp` 极细分割线与 GPU 加速连续超椭圆圆角（`RoundedSuperellipseBorder`）。
  - 集成并适配本地化 `packages/flutter_miuix`（全面迁移至 Flutter 3.50 `package:material_ui/material_ui.dart`），默认极简蓝（`#007AFF` / `#0A84FF`），同时支持 HyperOS 蓝、自定义主题色与 Android Monet 动态取色。
- **零闪烁单遍折叠导航与流畅动效**
  - 自研单遍布局 `MiuixSliverNavigationBar` / `MiuixSliverPage`，彻底消除异步测量导致的首帧遮挡与跳动，支持滚动毛玻璃渐变、丝滑大标题收起、回弹物理滚动与柔和的 `350ms` iOS 侧滑转场。
- **直观易懂的全应用交互重构**
  - **设置 5 大核心模块 + 独立二级子页面**：统一晦涩命名、移除失效冗余开关；每个一级模块只保留日常高频选项，所有进阶微调归入清晰的 **「更多自定义」二级子页**，并支持顶部全局搜索一键直达。
  - **播放器双层极简控制面板**：精简竖屏右上角杂乱图标为 3 个核心按键；点开「更多」即可通过顶部快捷胶囊（稍后再看 / 离线缓存 / 听视频 / 后台播放）与「画质与播放」「弹幕、字幕与投屏」快速操作，画面翻转、超分、CDN、解码、字幕文件与空降片段收纳在平滑切换的 **「更多播放工具」** 子视图中。
  - **视频详情与「我的」页面减负**：视频详情页互动栏精简为 5 个宽敞核心按钮（点赞 / 投币 / 收藏 / 缓存 / 分享）并配极简胶囊关注键，「不喜欢」收拢至右上角菜单；「我的」页顶栏仅保留主题与设置，将「无痕浏览」「切换账号」「我的评论」升级为带文字标签的快捷胶囊栏。

---

## 设置架构一览（5 大模块 + 二级子页）

| 一级模块 | 首页直接呈现（高频常用） | 二级子页面（「更多自定义」） |
| :--- | :--- | :--- |
| **外观与导航** | 深浅外观、主题配色、纯黑深色模式、播放页深色、字体与字号、界面缩放、启动页、首页频道、底部导航栏、悬浮底栏、滚动隐藏顶/底栏 | **图片与动效**（封面清晰度、刷新率、过渡与弹簧动画）<br>**平板与大屏布局**（横屏适配、侧边栏、列表列宽）<br>**界面显示细节**（角标装饰、我的页模块、主页与窗口微调） |
| **播放与画质** | Wi-Fi / 流量默认画质与音质、免登录 1080P、自动播放、默认倍速、播完后动作、全屏策略、后台继续播放、画中画与音频通知 | **手势与播放控制**（双击/滑动时长、字幕、音量均衡、超分、全屏按钮与分P）<br>**直播与横屏播放**（直播画质、粉丝牌、SuperChat、横屏分栏）<br>**解码、CDN 与缓冲**（硬件加速、编码格式、CDN 线路测速、MPV 底层参数） |
| **弹幕、评论与动态** | 默认开启弹幕、点击弹幕、会员彩色/合并弹幕、行高；评论显示、默认排序、楼中楼排序、折叠行数；默认动态分类、未读检查、互动内容、瀑布流 | **反诈检查与展示细节**（发评/动态反诈、记录评论、线程折叠阈值、动态页 UP 栏布局、详情页操作栏） |
| **内容过滤与净化** | 推荐内容来源、保留上次推荐、上次看到位置、自动跳过广告片段（空降助手）、自动跳过番剧片头/片尾、开启 AI 总结、屏蔽带货评论/动态、黑名单管理 | **关键词屏蔽规则**（标题、分区、评论、动态关键词过滤）<br>**精细过滤条件**（点赞率/时长/播放量阈值、已关注豁免、评论 `@` 净化） |
| **通用与隐私** | 触感反馈、手势侧滑返回、一键快速收藏、系统浏览器打开链接、追番时间表、热门推荐入口、搜索建议/历史、缓存大小/路径、静默存图、Live Photo、检查更新 | **搜索热词展示**（大家都在搜、搜索发现、默认词）<br>**网络、隐私与底层**（代理、HTTP/2、重试、SSL 校验、buvid、账号模式、私有存储与滑动阈值） |

此外提供独立的 **WebDAV 云端备份**、**切换账号 / 退出登录** 以及 **关于（含缓存清理与配置导入导出）** 入口。

---

## 下载安装

前往 [Releases](https://github.com/revolutionaryA/PiliPlus-MIUIX/releases) 下载最新版本，或直接获取 `arm64-v8a` 安装包：

- **Android (`arm64-v8a`, 包名 `io.piliplus.miuix`)**：[PiliPlus_miuix_2.2.1_arm64-v8a.apk](https://github.com/revolutionaryA/PiliPlus-MIUIX/raw/apk-release/PiliPlus_miuix_2.2.1_arm64-v8a.apk)
- **SHA-256 校验**：[SHA256SUMS.txt](https://github.com/revolutionaryA/PiliPlus-MIUIX/blob/apk-release/SHA256SUMS.txt)

> **共存提示**：本包采用独立包名 `io.piliplus.miuix`，可直接与原版 `com.example.piliplus` 等其他 PiliPlus 构建同时安装使用；若之前安装过旧版 `com.example.piliplus` 的 MIUIX 构建，可按需卸载旧包。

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

产物位于 `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`。如需一次性构建全架构包，去掉 `--target-platform android-arm64` 即可。

---

## 声明与致谢

本项目仅用于个人学习与技术交流，请于下载后 24 小时内删除。所有接口均来自公开渠道，不提供任何破解或侵权内容。

致敬以下开源项目与作者：

- 上游主项目：[bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- 早期上游与原作者：[orz12/PiliPalaX](https://github.com/orz12/PiliPalaX) · [guozhigq/pilipala](https://github.com/guozhigq/pilipala)
- MIUIX 设计与 Flutter 组件移植：[compose-miuix-ui/miuix](https://github.com/compose-miuix-ui/miuix) · [ChuxinNeko/flutter_miuix](https://github.com/ChuxinNeko/flutter_miuix)
- 播放器与基础库：[media-kit](https://github.com/media-kit/media-kit) · [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect) · [dio](https://pub.dev/packages/dio)
