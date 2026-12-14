<div align="center">
  <img width="144" height="144" src="assets/images/logo/logo.png" alt="PiliPlus MIUIX Logo" />
  <h1>PiliPlus MIUIX</h1>
  <p><strong>极简 iOS × 类 MIUIX 风格的第三方 Bilibili Flutter 客户端</strong></p>

  <p>
    简体中文 · <a href="README.en.md">English</a>
  </p>

  <p>
    <a href="https://github.com/revolutionaryA/PiliPlus-MIUIX/releases">
      <img src="https://img.shields.io/github/v/release/revolutionaryA/PiliPlus-MIUIX?label=Release&color=007AFF" alt="Release" />
    </a>
    <img src="https://img.shields.io/github/repo-size/revolutionaryA/PiliPlus-MIUIX?color=34C759" alt="Repo Size" />
    <img src="https://img.shields.io/github/stars/revolutionaryA/PiliPlus-MIUIX?color=5856D6" alt="Stars" />
    <img src="https://img.shields.io/badge/Flutter-3.50.3-02569B?logo=flutter" alt="Flutter 3.50.3" />
  </p>
</div>

---

## 简介

**PiliPlus MIUIX** 基于 [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus) 深度重构视觉与交互体系：在完整保留原生播放、弹幕、评论、动态、缓存与高自定义能力的基础上，融合 **MIUIX（HyperOS 连续超椭圆曲线与原生组件）** 与 **iOS 极简分组美学**，打造轻量、克制、顺滑的日常观影体验。

### 设计亮点

- **极简 iOS × 类 MIUIX 视觉语言**
  - 浅色模式采用通透分组画布（`#F2F2F7` / `#FFFFFF`），深色模式采用纯正 OLED 画布（`#000000` / `#1C1C1E`，纯黑模式 `#121214`），搭配 `0.5dp` 极细分割线与 GPU 加速连续超椭圆圆角（`RoundedSuperellipseBorder`）。
  - 集成并适配本地化 `packages/flutter_miuix`（全面迁移至 Flutter 3.50 `package:material_ui/material_ui.dart`），默认极简蓝（`#007AFF` / `#0A84FF`），同时支持 HyperOS 蓝、自定义主题色与 Android Monet 动态取色。
- **零闪烁单遍折叠导航与流畅动效**
  - 自研单遍布局 `MiuixSliverNavigationBar` / `MiuixSliverPage`，彻底消除异步测量导致的首帧遮挡与跳动，支持滚动毛玻璃渐变、丝滑大标题收起、回弹物理滚动与柔和的 `350ms` iOS 侧滑转场。
  - 优化 `MiuixPressable` 弹簧阻尼与按压高亮透明度，顶底栏收起与弹窗切换更轻盈跟手。
- **高自定义，但不打扰日常使用（分层设置体系）**
  - 将原先零散的 9 类近 200 项设置系统性重组为 **6 个核心模块**；每页优先展示高频常用卡片，子页隐藏杂乱图标保持纯文字极简排版；所有低频、MPV 底层参数、细粒度屏蔽规则统一收纳入页底默认折叠的 **「高级自定义」** 区，并且全部可通过顶部 **设置搜索** 一键直达。

---

## 设置架构一览

| 模块 | 日常常用（直接呈现） | 高级自定义（默认折叠，按需展开） |
| :--- | :--- | :--- |
| **外观与显示** | 主题模式、应用主题、纯黑模式、字体、缩放、帧率、图片质量、启动页与底栏导航 | 过渡动效与弹簧参数、平板横屏/侧栏、列表宽度、瀑布流、未读角标、装饰与桌面窗口 |
| **画质与解码** | 默认/蜂窝画质、默认/蜂窝音质、直播画质、硬件解码、免登录 1080P、定向流量 | CDN / 直播 CDN 与测速、音频输出、首选解码格式、MPV 缓冲大小/时长与同步参数 |
| **播放与手势** | 自动播放、全屏方向、倍速、跳过片头尾、后台播放/画中画、手势、字幕、音量均衡、超分 | 双击/滑动时长、全屏按钮显隐、高能进度条、分 P 续播/倒序、直播 SuperChat、横屏侧栏 |
| **弹幕与互动** | 弹幕开关/点击/行高/彩色/合并、评论开关与排序、评论折叠行数、动态展示与未读检查 | 发评反诈、动态反诈、线程式评论折叠阈值、评论区搜索关键词、动态争议提示 |
| **推荐与过滤** | 首页推荐来源、刷新保留、空降助手（SponsorBlock）、AI 总结、标题/分区/评论/动态关键词屏蔽 | 点赞率/时长/播放量阈值过滤、已关注豁免、相关视频过滤、带货评论/动态与 `@` 拦截 |
| **通用与网络** | 震动反馈、侧滑返回、快速收藏、外部浏览器、搜索开关、黑名单、缓存管理、图片下载、更新检查 | 网络代理、HTTP/2、连接重试、SSL 校验、buvid、账号模式说明、私有存储与滑动阈值 |

此外提供独立的 **WebDAV 云端备份**、**多账号切换 / 登出** 以及 **关于（含缓存清理与配置导入导出）** 入口。

---

## 核心功能

- **多平台架构**：Android（主要优化构建目标）、iOS、平板横屏、Windows、Linux。
- **浏览与发现**：App / Web / 桌面推荐流、热门、番剧、直播、分区、全站搜索（热搜、建议、历史与筛选）。
- **专业播放器**：基于 `media-kit` / `libmpv`，支持硬件解码、Anime4K 超分辨率、音量均衡（`loudnorm`）、高能进度条、缩略图预览、SponsorBlock 空降助手、字幕、后台播放、画中画（PiP）与 DLNA 投屏。
- **弹幕与社区**：普通/高级/彩色/合并弹幕、移动端点击弹幕交互、主楼与楼中楼评论、动态发布/转发/编辑、专栏图文、Live Photo 预览与站内私信。
- **账号与数据**：多账号管理、无痕模式、离线缓存、稍后再看、收藏夹管理、历史记录与 WebDAV / 本地 JSON 导入导出。

---

## 下载安装

前往 [Releases](https://github.com/revolutionaryA/PiliPlus-MIUIX/releases) 下载最新版本，或直接获取 `arm64-v8a` 安装包：

- **Android (`arm64-v8a`)**：[PiliPlus_miuix_2.2.1_arm64-v8a.apk](https://github.com/revolutionaryA/PiliPlus-MIUIX/raw/apk-release/PiliPlus_miuix_2.2.1_arm64-v8a.apk)
- **SHA-256 校验**：[SHA256SUMS.txt](https://github.com/revolutionaryA/PiliPlus-MIUIX/blob/apk-release/SHA256SUMS.txt)

> **安装提示**：预构建包使用默认调试签名回退（APK Signature Scheme v2）。若设备上已安装其他签名版本的 PiliPlus，请先卸载后再安装。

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

# 3. 静态分析与 MIUIX 组件冒烟测试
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
