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

- **独立包名共存（`io.piliplus.miuix`）**
  - 应用名称为 **PiliPlus MIUIX**，采用独立 `applicationId`（`io.piliplus.miuix`）与独立 `DocumentsProvider` 权限标识，可直接与原版 PiliPlus 或其他构建**同机共存安装**，数据互不冲突。
- **现代化 iOS × MIUIX 视觉语言**
  - 浅色通透分组画布（`#F2F2F7` / `#FFFFFF`）与 OLED 深色画布（`#000000` / `#1C1C1E`，纯黑 `#121214`），搭配 `0.5dp` 极细分割线与 GPU 加速连续超椭圆圆角（`RoundedSuperellipseBorder`）。
  - 悬浮底栏与悬浮动作菜单采用 **液态毛玻璃（Liquid Glass）** 实时模糊与细腻高光描边；自研单遍折叠导航 `MiuixSliverNavigationBar` 彻底消除首帧遮挡与跳动。
- **极少常驻按钮 + 直观手势与毛玻璃菜单**
  - **视频卡片零冗余按钮**：彻底移除首页、推荐、搜索与相关视频卡片右下角的 `⋮` 按钮，改为**长按（桌面端右键）卡片呼出带封面预览的毛玻璃快捷菜单**（稍后再看、复制 BV、保存封面、AI 总结、访问 UP、不感兴趣、拉黑、无痕浏览）。
  - **极简视频播放器与详情页**：竖屏播放器顶栏仅留 2 枚悬浮半透明圆键（画中画 + 更多控制），底栏仅留播放/时间/倍速（**长按倍速一键恢复 1.0X**）/选集/全屏；发弹幕与弹幕开关融合为一枚胶囊（**长按胶囊直达弹幕设置**）；视频详情页互动条收拢为 4 枚宽敞核心键（**长按分享呼出离线缓存/稍后再看/听音频/保存封面/不喜欢**）；所有画面翻转、画幅比例、超分辨率、CDN、解码、字幕文件与空降片段收纳在平滑切换的双层「播放控制」面板中。
  - **首页与「我的」页减负**：首页搜索栏升级为胶囊形态，**长按头像即可随时呼出无痕/主题/账号/设置快捷菜单**；「我的」页顶栏仅留单一设置键（长按同样呼出快捷菜单），个人卡片内置简洁 `•••` 与无痕状态标。
- **直观有规律的 iOS 风格设置架构**
  - 「外观与导航」顶部内置 **三联小屏外观预览卡（浅色 / 深色 / 跟随系统）与主题色点直选**，轻点即刻生效无需弹窗。
  - 全量设置统一为 **5 大一级模块**，每页仅保留高频日常卡片 + iOS 风格脚注说明，所有深度自定义按单一功能场景拆分为带语义图标的清爽二级子页，并全量接入顶部设置搜索。

---

## 设置架构一览（5 大模块 + 规整二级子页）

| 一级模块 | 首页直接呈现（高频常用） | 二级子页面（「进阶自定义」） |
| :--- | :--- | :--- |
| **外观与导航** | 顶部三联小屏外观预览 & 主题色点直选、纯黑深色模式、播放页深色、主题配色、字体与字号、界面缩放、启动页、首页频道、底部导航栏、悬浮底栏 | **滚动与动效**（顶/底栏收起、刷新率、过渡与弹簧）<br>**图片与界面元素**（封面清晰度、角标装饰、我的页模块）<br>**平板与大屏布局**（横屏适配、侧边栏、列宽与窗口） |
| **播放与画质** | Wi-Fi / 流量默认画质与音质、免登录 1080P、自动播放、默认倍速、播完后动作、默认全屏方向、开播自动全屏 | **后台与画中画** · **播放手势与快捷键** · **字幕、音效与超分**<br>**播放器界面与分P** · **直播与横屏分栏** · **解码、CDN 与缓冲** |
| **弹幕、评论与动态** | 默认开启弹幕、点击弹幕、会员彩色/合并弹幕；评论开关与默认排序；默认动态分类、未读检查、动态互动、瀑布流 | **弹幕与评论细节**（行高、番剧评论、折叠行数、评论记录与反诈）<br>**动态布局与安全**（UP 栏位置、关注列表、详情底栏与动态反诈） |
| **内容过滤与净化** | 自动跳过广告片段（空降助手）、自动跳过番剧片头/片尾、开启 AI 视频总结、推荐内容来源、屏蔽带货评论/动态、黑名单管理 | **首页推荐流微调** · **关键词屏蔽规则** · **数值门槛与深度净化** |
| **通用与隐私** | 触感反馈、手势侧滑返回、一键快速收藏、系统浏览器打开链接、静默存图、搜索建议/历史、缓存大小/路径、检查更新 | **发现与搜索展示** · **网络与代理** · **隐私与底层参数** |

此外提供独立的 **WebDAV 云端备份**、**切换账号 / 退出登录** 以及 **关于（含缓存清理与配置导入导出）** 入口。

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
