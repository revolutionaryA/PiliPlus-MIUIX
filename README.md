<div align="center">
  <img width="144" height="144" src="assets/images/logo/logo.png" alt="PiliPlus MIUIX Logo" />
  <h1>PiliPlus MIUIX</h1>
  <p><strong>专为 Android 深度优化的极简 iOS 26 × 类 MIUIX 液态玻璃风格 Bilibili 客户端（支持独立包名共存）</strong></p>

  <p>
    简体中文 · <a href="README.en.md">English</a>
  </p>

  <p>
    <a href="https://github.com/revolutionaryA/PiliPlus-MIUIX/releases">
      <img src="https://img.shields.io/github/v/release/revolutionaryA/PiliPlus-MIUIX?label=Release&color=007AFF" alt="Release" />
    </a>
    <img src="https://img.shields.io/badge/Android-Only-34C759?logo=android" alt="Android Only" />
    <img src="https://img.shields.io/badge/Package-io.piliplus.miuix-34C759" alt="Package ID" />
    <img src="https://img.shields.io/badge/Flutter-3.50.3-02569B?logo=flutter" alt="Flutter 3.50.3" />
  </p>
</div>

---

## 简介

**PiliPlus MIUIX** 基于 [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus) 专为 **Android** 深度重构视觉特效、物理动效、设置体系与底层性能：移除 Windows / macOS / Linux / iOS 平台工程目录，融合 **iOS 26 液态玻璃着色器（GPU Fresnel 边缘高光）、Folme 物理弹簧动效与 120Hz 底层顺滑优化**，打造现代、高级且极简流畅的观影体验。

### 设计与性能亮点

- **高级 GPU 液态玻璃特效（`shaders/liquid_glass_rim.frag`）**
  - 自研纯解析 SDF GLSL 片段着色器（解析式边缘 Shader，不需要额外背景纹理；实际帧率取决于设备与渲染后端），在悬浮底栏、弹窗与毛玻璃控制面板边缘呈现 **Fresnel 定向高光、顶部玻璃液面弯月反光、微棱镜色散与跟随焦点的动态光晕**。
  - **液态拉伸悬浮底栏（`MiuixLiquidNavBar`）**：借鉴 iOS 26 / HyperOS 4 双边弹簧物理（前缘先行、后缘拉伸回弹），支持**横向手指滑动切换标签与触感刻度反馈**；首页频道栏升级为与手势实时联动的液态滑块胶囊（`MiuixLiquidTabBar`）；「我的」页头像卡内置主题色极光径向辉光。
- **全链路 Folme 物理弹簧动效（彻底告别生硬动画）**
  - **视差弹簧路由转场**：默认页面切换升级为 420ms Folme 物理弹簧转场（前景动态超椭圆圆角形变 + 环境阴影，底层 `-26%` 视差退让 + `0.968` 景深微缩 + 柔暗遮罩，完整保留 1:1 侧滑跟手返回）。
  - **交互式弹簧毛玻璃菜单与弹窗**：长按视频卡片 / 头像 / 分享触发的浮层菜单支持**实时背景模糊、Folme 弹性升起、上拉橡皮筋回弹与速度感知下滑关闭**；所有设置弹窗与分段控件全面切换为双边弹簧物理；卡片按压采用速度保持的弹性回弹。
- **专为 Android 打造的底层性能与体积优化**
  - **精简非 Android 平台工程**：彻底删除 `windows/`、`macos/`、`linux/`、`ios/` 目录、桌面端图标/工作流、137 KB Linux Fontconfig 绑定及部分桌面窗口/PiP/WebView 冗余逻辑，将 `PlatformUtils` 转为编译期常量，触发 Dart AOT 全量死代码消除。
  - **120Hz 底层流畅度调校**：支持按设备能力选择刷新率，默认跟随系统、开启 **VSync 触控输入重采样（`resamplingEnabled = true`）** 消除滑动微抖动、按性能档位分配 48 / 80 / 128 MiB 图片缓存上限、启动期异步预热 GLSL 着色器、按压控制器惰性分配（滚动列表未触摸卡片零 Ticker 开销）、移除折叠顶栏 `Opacity` 离屏层并对视频卡片与毛玻璃层施加 `RepaintBoundary` 隔离，原生 `MainActivity` 启动即零闪烁边到边沉浸显示，构建期裁剪 80+ 无用 AndroidX 语言资源与冗余 META-INF。
- **同步上游修复 + 精简设置 + 独立包名共存（`io.piliplus.miuix`）**
  - 已合并上游 `d1fdfa1` 修复，独立包名可与原版 PiliPlus 同机共存；设置采用精简分类的 iOS 风格列表，涵盖 5 大模块与顶部全量搜索。

---

## 渲染性能档位

在「设置 → 外观与显示 → 渲染性能档位」选择，重启后生效。自动档基于 Android 物理内存及低内存设备标记选择，不是 GPU 跑分；可手动覆盖。

| 档位 | 图片缓存上限 | 实时模糊半径 | MIUIX 背景快照 |
| --- | ---: | ---: | --- |
| 完整 | 128 MiB | 原值 | 原始采样 |
| 均衡 | 80 MiB | 原值的 60% | 降低采样比例 |
| 轻量 | 48 MiB | 关闭已接入路径 | 停止采集，玻璃表面采用实色 |

这些是配置预算，不是实测内存或性能提升。完整、均衡和轻量档均需真机验证。

---

## 设置架构一览（5 大精简模块）

| 一级模块 | 页面直接呈现（44dp 单行 iOS 列表） | 二级子页（按需收纳） |
| :--- | :--- | :--- |
| **外观与显示** | 顶部无文字三联小屏外观预览 & 主题色点直选、纯黑深色模式、播放页深色、字体与字号、界面缩放、屏幕刷新率、渲染性能档位、动效风格、页面过渡动画、图片清晰度；启动页、首页频道、底部导航栏、悬浮底栏、滚动隐藏顶/底栏 | **布局与大屏**（横屏适配、侧边栏、我的页模块、动态瀑布流） |
| **播放与画质** | Wi-Fi / 流量默认画质、Wi-Fi / 流量音质、免登录 1080P；自动播放、默认倍速、播完后动作、全屏方向、自动全屏、后台播放、退回桌面画中画、双击快进退、左右滑调亮/音量、自动字幕、迷你进度条 | **解码与线路**（硬解开关与模式、首选解码、超分辨率、CDN 线路与测速、直播画质、点播缓冲、音画同步） |
| **弹幕与互动** | 默认开启弹幕、点击弹幕、会员彩色弹幕、合并弹幕、弹幕行高；评论与楼中楼排序、评论折叠行数、显示视频评论、默认动态分类、检查未读动态 | 无（一屏直达） |
| **内容净化** | 自动跳过广告片段（空降助手）、自动跳过番剧片头/片尾、AI 视频总结；推荐内容来源、屏蔽带货评论/动态、黑名单管理 | **关键词屏蔽**（标题 / 分区 / 评论 / 动态关键词过滤） |
| **通用** | 触感反馈、手势侧滑返回、一键快速收藏、系统浏览器打开链接、静默存图；搜索建议/历史、最大缓存、私有存储访问、代理与检查更新 | 无（一屏直达） |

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

# 3. 静态分析与完整测试（Linux runner 需安装原生测试依赖）
flutter analyze --no-pub --no-fatal-infos
flutter test --no-pub

# 4. 构建 Android Release APK（--no-pub 以保留 material_ui 补丁）
flutter build apk --release --target-platform android-arm64 --split-per-abi --no-pub
```

产物位于 `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`。

Linux 测试环境的依赖安装见 [Build 工作流](.github/workflows/build.yml)。PR 和 main 更新执行静态分析与测试；手动运行 Build 才会打包 Android。代码合并不等于已发布新的 APK，安装包仍以 Releases 或发布分支为准。

---

## 声明与致谢

本项目仅用于个人学习与技术交流，请于下载后 24 小时内删除。所有接口均来自公开渠道，不提供任何破解或侵权内容。

致敬以下开源项目与作者：

- 上游主项目：[bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- 早期上游与原作者：[orz12/PiliPalaX](https://github.com/orz12/PiliPalaX) · [guozhigq/pilipala](https://github.com/guozhigq/pilipala)
- MIUIX 设计与 Flutter 组件移植：[compose-miuix-ui/miuix](https://github.com/compose-miuix-ui/miuix) · [ChuxinNeko/flutter_miuix](https://github.com/ChuxinNeko/flutter_miuix)
- 播放器与基础库：[media-kit](https://github.com/media-kit/media-kit) · [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect) · [dio](https://pub.dev/packages/dio)
