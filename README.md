<div align="center">
  <img src="assets/images/logo/logo.png" width="112" alt="PiliRev" />
  <h1>PiliRev</h1>
  <p>为 Android 打造的轻量、流畅、现代化 Bilibili 第三方客户端</p>

  <a href="https://github.com/revolutionaryA/PiliPlus-MIUIX/releases"><img alt="beta1" src="https://img.shields.io/badge/Version-beta1-007AFF" /></a>
  <img alt="Android" src="https://img.shields.io/badge/Platform-Android-34A853?logo=android&logoColor=white" />
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.50.3-02569B?logo=flutter" />
  <a href="https://github.com/revolutionaryA/PiliPlus-MIUIX/actions/workflows/build.yml"><img alt="Build" src="https://github.com/revolutionaryA/PiliPlus-MIUIX/actions/workflows/build.yml/badge.svg?branch=main" /></a>

  简体中文 · <a href="README.en.md">English</a>
</div>

## 关于项目

PiliRev 基于开源项目 [PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)，以 Android 视频浏览与播放体验为中心。新设计方向采用中性色、圆润线性图标、胶囊控件和克制的局部磨砂，保留视频客户端原有的信息布局与业务功能。

**现有 beta1 是旧品牌下的公开测试安装包，并非稳定版。** PiliRev UI 正在准备迁移，目前的源码品牌与新设计基础并不代表已发布新版。详见 [UI 重构路线](docs/pilirev-ui-refactor.md)。

## 下载

前往 [Releases](https://github.com/revolutionaryA/PiliPlus-MIUIX/releases) 查看 beta1 预发布及 APK；如尚未出现，请查看 [Actions 构建状态](https://github.com/revolutionaryA/PiliPlus-MIUIX/actions/workflows/build.yml)。

| 架构 | 适用设备 |
| --- | --- |
| arm64-v8a | 主流 64 位 Android 手机和平板 |
| armeabi-v7a | 支持 32 位 ARM 的旧设备 |
| x86_64 | 对应架构的 Android 模拟器或设备 |

下载后可通过发布页的 `SHA256SUMS.txt` 校验文件完整性。应用包名为 `io.piliplus.miuix`，可与原版共存；覆盖安装还要求签名一致。建议先备份设置，勿将 Beta 当作唯一可用版本。

## 当前 beta1 功能（迁移期间保留）

- **液态玻璃**：GPU 边缘高光、毛玻璃悬浮底栏、弹窗和连续圆角。
- **物理动效**：弹性页面转场、跟手侧滑返回、液态标签切换与视频封面转场。
- **性能控制**：支持刷新率选择、图片缓存预算及分档玻璃渲染；默认刷新率跟随系统。
- **播放体验**：视频画质和音质选择、硬件解码、弹幕、字幕、画中画及投屏等。
- **统一设置**：五大设置模块、搜索、主题及导航自定义、WebDAV 备份。

### 渲染性能档位

设置 → 外观与显示 → 渲染性能档位。重启生效；自动档基于 Android 内存信息选择，也可手动覆盖。

| 档位 | 图片缓存上限 | 模糊半径 | 玻璃背景采集 |
| --- | ---: | ---: | --- |
| 完整 | 128 MiB | 原值 | 原始采样 |
| 均衡 | 80 MiB | 原值的 60% | 降低采样 |
| 轻量 | 48 MiB | 已接入路径关闭 | 关闭，使用实色表面 |

这些数值是配置预算，并非实测性能提升。

## beta1 更新

- 优化路由保护、动画及 Shader 生命周期。
- 为视频首帧封面等待加入异常和超时兜底。
- 恢复必要设置入口，修复搜索与旧配置兼容问题。
- 将渲染档位接入应用和 MIUIX 玻璃渲染路径。
- 修复 DLNA 控制地址，改进网络证书验证。
- 接入静态分析、回归测试及 Android 构建流程。

## 开发与构建

Flutter 3.50.3、Dart 3.14.x、JDK 21、Android SDK 37；Android NDK 版本由 Flutter/Gradle 配置决定。需要 PowerShell 7 应用依赖补丁。

```bash
git clone https://github.com/revolutionaryA/PiliPlus-MIUIX.git
cd PiliPlus-MIUIX
pwsh lib/scripts/patch.ps1 android
flutter analyze --no-pub --no-fatal-infos
flutter test --no-pub
flutter build apk --release --split-per-abi --no-pub
```

Linux 测试依赖及正式版本生成步骤见 [Build 工作流](.github/workflows/build.yml)。主分支推送及 PR 会触发质量检查，正式发布需完成构建和测试。源码版本使用 `2.2.1-beta1`，发布标签为 `beta1`。

## 致谢与声明

感谢 [PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)、[PiliPalaX](https://github.com/orz12/PiliPalaX)、[PiliPala](https://github.com/guozhigq/pilipala)、[MIUIX](https://github.com/compose-miuix-ui/miuix)、[flutter_miuix](https://github.com/ChuxinNeko/flutter_miuix)、[media-kit](https://github.com/media-kit/media-kit) 及相关开源贡献者。

本项目仅供个人学习与技术交流，非哔哩哔哩官方客户端。请遵守相关平台服务条款；许可证见 [LICENSE](LICENSE)。
