# QuotaRoom / 额度空间

[![GitHub release](https://img.shields.io/github/v/release/StarryCognet/quotaroom)](https://github.com/StarryCognet/quotaroom/releases/latest)
[![License: GPL-3.0](https://img.shields.io/github/license/StarryCognet/quotaroom)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-Android%207.0%2B%20%7C%20Windows%2010%2B-3DDC84?logo=android)](https://github.com/StarryCognet/quotaroom/releases/latest)

> 所有套餐的额度空间，一眼看清。

QuotaRoom 是一个本地优先的多厂商额度面板，提供 **Android** 与 **Windows 桌面** 两个客户端：配额窗口、Token 构成、模型排行、使用记录集中在同一处，打开即见。目前支持 **OpenCode Go**（Cookie 登录 + 用量历史）、**OpenKodo** 与 **Command Code**（API Key 实时额度），**OpenDesign Go** 可在添加账户时查看套餐档位。手机和电脑共用同一套 Flutter 代码，数据分别保存在本机 SQLite 中，凭证只用于请求对应厂商的官方接口。

QuotaRoom 是 [GoGauge (opencode-go-gauge)](https://github.com/yphyphyph/opencode-go-gauge) 的 **Flutter 移植版与品牌重构**。v2.3.0 起界面采用 FlClash 风格的 [prism_ui](https://github.com/chen08209/prism_ui)，项目按 **GPL-3.0** 开源（上游 GoGauge 代码保留 MIT）；不是 OpenCode、GoGauge 或 FlClash 官方发布的产品。

## 截图

| Windows 桌面端 | Windows 登录 |
| --- | --- |
| ![Windows 桌面端首页](docs/screenshot-desktop-home.png) | ![Windows 登录](docs/screenshot-desktop-login.png) |

| 统计 | 模型用量 |
| --- | --- |
| ![桌面统计](docs/screenshot-desktop-stats.png) | ![模型用量](docs/screenshot-desktop-models.png) |

| 记录 | 记录明细 |
| --- | --- |
| ![桌面记录](docs/screenshot-desktop-records.png) | ![记录明细](docs/screenshot-desktop-record-detail.png) |

| Key 用量 | 账号 |
| --- | --- |
| ![Key 用量](docs/screenshot-desktop-keys.png) | ![桌面账号](docs/screenshot-desktop-accounts.png) |

| 设置 | 关于 |
| --- | --- |
| ![桌面设置](docs/screenshot-desktop-settings.png) | ![桌面关于](docs/screenshot-desktop-about.png) |

| 开源许可 |
| --- |
| ![桌面许可](docs/screenshot-desktop-licenses.png) |

*Windows 桌面端全部页面使用 prism_ui：可折叠侧栏、bento 首页、悬浮导航、squircle 卡片和 prism_ui 弹窗 / 表单 sheet。截图使用独立演示库生成。*

| 首页 | 登录 |
| --- | --- |
| ![首页](docs/screenshot-home.png) | ![登录](docs/screenshot-login.png) |

| 统计 | 记录 |
| --- | --- |
| ![统计](docs/screenshot-stats.png) | ![记录](docs/screenshot-records.png) |

| Key 用量 | 账号 |
| --- | --- |
| ![Key 用量](docs/screenshot-keys.png) | ![账号](docs/screenshot-accounts.png) |

| 深色模式 | 关于 |
| --- | --- |
| ![深色](docs/screenshot-dark.png) | ![关于](docs/screenshot-about.png) |

> 桌面截图使用独立的演示数据库生成。移动端截图为 v2.1.1 的 Android 版；v2.3.0 的 prism 移动布局使用悬浮 dock，可在 Windows 窄窗口复现。

## 下载

- 最新版：[GitHub Releases](https://github.com/StarryCognet/quotaroom/releases/latest)
- 从 v2.4.0 起，每个 Release 同时提供：
  - `QuotaRoom-v2.5.0.apk`：Android 7.0+ 安装包
  - `QuotaRoom-v2.5.0-windows-x64-setup.exe`：Windows 安装版
  - `QuotaRoom-v2.5.0-windows-x64.zip`：Windows 免安装便携版
  - `QuotaRoom-v2.5.0-windows-x64-single.exe`：Windows 单文件自解压版
  - `SHA256SUMS.txt` / `SHA256SUMS-windows.txt`：校验和

> APK 使用项目固定的 release 签名（keystore 由 GitHub Actions Secrets 保存，不在仓库内），后续版本可直接覆盖升级。包名是 `com.starrycognet.quotaroom`，与旧版 GoGauge Mobile 是独立应用，可以并存。Windows 版解压即用，更新时解压覆盖原目录即可。

## 更新记录

- **v2.5.0**：从 OpenCode Go 专用面板扩展为多厂商额度面板——新增 OpenKodo（`ok_live_` Key，5 小时 / 7 天 / 本月三窗口）与 Command Code（Studio API Key，月度额度 + 5 小时 / 每周窗口）实时额度；OpenDesign Go 在添加账户时展示套餐档位，暂不读取实时额度。登录页新增「添加其他厂商（API Key）」入口；数据库升级到 v4，账户新增 `provider` 列并自动迁移，账户去重按「厂商 + 凭证 + 工作区」判断；用量历史同步仍只对 OpenCode 生效。OpenCode 的 Cookie 登录方式不变。
- **v2.4.0**：Windows 桌面壳补齐——系统托盘、关闭到托盘、开机隐藏启动、单实例、窗口位置 / 大小记忆、通知点击唤醒；安装版应用内更新会下载 setup、校验 SHA-256 并静默安装。新增全局搜索（`Ctrl+K`）、模型详情、会话详情、当前筛选 CSV 导出、自定义时间范围、数据管理（数据库大小 / 完整性检查 / VACUUM / 清理当前账号）、提醒阈值 / 夜间免打扰 / 通知历史。同一 Cookie 的不同工作区现在拆分为独立账号；同步增加跨 isolate 租约与“最后成功时间”；恢复数据不再被自动清理。页面最大宽度 1180px，支持系统减少动画。新增 macOS / Linux runner 与手动 CI 构建。
- **v2.3.0**：全页面迁移到 FlClash 风格 prism_ui——首页、统计、记录（会话 / 明细 / Key）、账号、设置、关于、开源许可、登录页与 WebView 登录全部换新；桌面可折叠侧栏、移动悬浮 dock（下方无独立背景层）、squircle 卡片、tinted surface、bento 首页；页面 / 子 Tab / 路由切换、卡片入场、KPI 数值、进度条与图表绘制均带过渡动画。趋势图、柱状图、环形图、sparkline 改为 prism 配色 + CustomPainter，不再依赖 Material 页面或 fl_chart；项目许可证切换为 GPL-3.0（上游 GoGauge 代码保留 MIT）。
- **v2.2.0**：新增 Windows 桌面端——FFI SQLite、Windows 凭据管理器存储 Cookie、浏览器登录 + 粘贴 Cookie、宽屏左侧导航与快捷键（`Ctrl+1…5`、`Ctrl+R`/`F5`）、Windows Toast 提醒、桌面「另存为」导出、更新公告识别 Windows 便携版 zip；Android 功能、包名、签名与数据格式保持不变。
- **v2.1.1**：修正更新公告彩带动效——弹窗完全出现后再播放，时长延长到 3 秒，粒子从标题下方朝下喷洒，暗色 / AMOLED 下也清晰可见。
- **v2.1.0**：应用内更新流程——启动后每日自动检查 GitHub Release，发现新版本时弹出带彩带效果的更新公告，展示版本与更新内容；点击「下载并安装」显示实时进度并自动拉起 Android 系统安装器，首次安装引导授权「安装未知应用」；「稍后再说」后同一版本不再反复弹窗。
- **v2.0.0**：额度节奏 / 预计耗尽、每日预算、额度与预算本地提醒；统计页新增周期对比、模型 × Key、最贵请求 Top 5；记录页支持搜索与时间 / 模型 / Key 筛选，Key 卡片可下钻并显示 7 日 sparkline；新增 Android 桌面小组件、WorkManager 后台同步、长按快捷方式、检查更新、CSV 导出、数据库备份 / 恢复、用量摘要分享、同步日志与 AMOLED 纯黑主题。
- **v1.2.0**：记录页新增「Key 用量」Tab，按 API Key 合并请求数 / Token / 费用 / 占比 / 最后使用时间；会话与记录列表移除分页器，滚动到底自动加载更多；新增 keyStats 聚合查询与测试；版本 1.2.0。
- **v1.1.0**：UI/UX 重构——首页配额合并为紧凑三行、KPI 减到 4 个、趋势图上移；配额改为「已用% + 剩余% + 绝对重置时间」并加入健康度配色；本地数据优先渲染、配额异步刷新；首页/统计/记录/账号下拉刷新统一；记录页固定分页器 + 紧凑卡片与短时间格式；统计页改为 KPI → 趋势 → 模型 → Token 构成；账号页账户卡前置；暗色对比度、图表字号、同步状态点、首次同步提示；补充异常隔离。
- **v1.0.1**：修复登录后自动同步定时器未启动、记录/会话页同步后不刷新、退出当前账号后出现空账号面板、模型环形图超过 5 个模型时总数漏算；新增「项目主页 / 问题反馈」入口；版本号 1.0.1。
- **v1.0.0**：首个 QuotaRoom 版本。

## 来源与声明 / Source & Attribution

- 上游作者：yphyphyph
- 上游协议：MIT（上游 GoGauge 代码；完整 MIT 文本见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)）
- 本仓库协议：GPL-3.0（v2.3.0 起；v2.2.0 及更早版本为 MIT）
- 上游项目：<https://github.com/yphyphyph/opencode-go-gauge>
- 界面来源：[FlClash](https://github.com/chen08209/FlClash) 与 [prism_ui](https://github.com/chen08209/prism_ui)（均为 GPL-3.0，Copyright (c) chen08209 and contributors）
- 本仓库的改动：品牌重构为 QuotaRoom / 额度空间，使用新包名 `com.starrycognet.quotaroom` 和原创容量罐图标；用 Flutter/Dart 重写界面；把上游 Python 的 API 客户端、配额解析、SQLite 聚合、增量/全量同步游标移植到 Dart；新增 Android 内置 WebView 登录、原生 CookieManager 桥、移动端底部导航、图表、深浅色与中英切换、Keystore 凭证存储、App 内开源许可页。
- 本仓库在 v2.2.0 新增 Windows 桌面端；v2.3.0 将全部页面切换为 FlClash 风格 prism_ui：宽屏可折叠侧栏、移动悬浮 dock、squircle 卡片、tinted surface、bento 首页与 prism_ui 登录页；同时保留 FFI SQLite、Windows 凭据管理器 / AES-GCM 凭证存储、系统浏览器 + Cookie 登录、Toast 通知与桌面导出流程。
- 本仓库的前身是 [StarryCognet/gogauge-mobile](https://github.com/StarryCognet/gogauge-mobile)（GoGauge Mobile v1.0.0）；QuotaRoom 使用新包名，与旧版是独立应用。
- 上游的 Windows 桌面版是独立项目，本仓库的 Windows 版是基于本仓库 Flutter 代码的独立实现，并非上游桌面版代码。
- 通用逻辑问题欢迎同时反馈给上游；移动端 / 桌面端适配问题请在本仓库提 issue。

This is a community-maintained Flutter port and rebrand of GoGauge, not an official OpenCode or upstream release. The Windows desktop client in this repository is an independent Flutter implementation, not the upstream Python desktop application. See [NOTICE](NOTICE) and [LICENSE](LICENSE) for details.

**商标**：OpenCode、OpenCode Go 以及 App 中展示的模型名称/图标（DeepSeek、GLM、GPT、Grok、Kimi、Meta、MiMo、MiniMax、Qwen、Hunyuan）归各自所有者所有，仅用于标识被测服务与模型；本项目与它们没有关联或背书关系。

## 功能

### Android 与 Windows 共用

- 配额空间：滚动 5 小时 / 每周 / 每月，进度条 + 剩余百分比 + 重置倒计时
- 多厂商账户：OpenCode Go（Cookie）、OpenKodo / Command Code（API Key），同一面板分厂商展示额度窗口
- 用量概览：缓存命中率、缓存命中量、总 Token、请求数、费用（USD/CNY 实时汇率）、会话数
- 今日 24 小时输入/输出柱状图
- Token 构成：输入 / 输出 / 推理 / 缓存读 / 缓存写 / 会话数
- 模型用量环形图 + 排行，支持输入 / 输出 / 成本维度切换
- 30 天用量趋势（Token / 请求 / 费用双轴）
- 会话用量聚合（按 sessionID 分组，无 session 时按 key 拆分）
- Key 用量：按 API Key 合并请求数 / Token / 费用 / 占比 / 最后使用时间
- 请求级使用记录，滑到底自动加载 + 搜索 + 时间 / 模型 / Key 筛选
- 全局搜索（`Ctrl+K`）：跨记录 / 会话 / Key / 模型 / 账号搜索并跳转
- 模型详情：趋势、主要 Key、最近记录；会话详情：完整 ID、统计与最近记录
- Key 用量下钻：点按 Key 直接查看该 Key 的记录与 7 日趋势
- 额度节奏与预计耗尽时间、每日预算、额度 / 预算本地提醒
- 周期对比、模型 × Key 组合排行、最贵请求 Top 5
- 同步日志、CSV 导出（支持当前筛选）、SQLite 备份 / 恢复、用量摘要
- 自定义时间范围：任意起止日期、最近 7/30/90 天、本月、上月
- 数据管理：数据库大小、临时文件清理、完整性检查、VACUUM、清理当前账号
- 提醒中心：额度 / 预算阈值、22:00–08:00 夜间免打扰、通知历史
- 应用内更新检查；Android 校验 SHA-256 后安装 APK，Windows 下载安装版并静默升级
- 多账号：添加 / 切换 / 重命名 / 重新登录 / 退出 / 删除
- 自动增量同步（1/5/15/30 分钟），同步范围（30/60/90/180 天 / 全部）
- 浅色 / 深色 / 跟随系统 / AMOLED 纯黑，中文 / English，CNY / USD
- FlClash 风格 prism_ui 外壳：桌面可折叠侧栏、移动悬浮 dock、squircle 卡片、tinted surface、bento 首页与 prism_ui 登录页
- 全局过渡动画：TabBarView 页面滑动、子 Tab 滑动、路由 slide + fade、卡片入场、KPI 数值切换、进度条增长、图表绘制动画
- 悬浮 dock 直接覆盖在可滚动内容上，底部不再有空白的独立背景层
- 数据本地优先；登录凭证加密存储
- 关于页内置许可查看器，展示 GPL-3.0、上游 MIT 文本与 FlClash / prism_ui 第三方声明

### Windows 桌面端

- 三种分发形态：安装版 `setup.exe`、便携版 zip、单文件 `single.exe`
- 宽度 ≥ 700px 使用左侧导航栏（≥ 900px 可展开，窄窗口自动收起为图标栏）；宽度 < 700px 切换为 FlClash 风格悬浮 dock
- 内容区最大 1180px 居中，卡片使用 squircle 连续圆角与 tinted surface
- `Ctrl+1…5` 切换首页 / 统计 / 记录 / 账号 / 设置，`Ctrl+K` 全局搜索，`Ctrl+R` / `F5` 立即同步
- 系统托盘、关闭到托盘、开机隐藏启动、单实例、窗口位置 / 大小记忆
- 系统浏览器打开 opencode.ai，登录后粘贴 `__Host-console_session`
- Windows Toast 额度 / 预算提醒，点击 Toast 唤醒窗口
- CSV / 数据库备份使用系统「另存为」对话框，用量摘要复制到剪贴板
- SQLite 通过 FFI 运行，数据位于 `%APPDATA%\StarryCognet\QuotaRoom\quotaroom.db`

### Android 专属

- 内置 WebView 登录 + HttpOnly Cookie 原生桥；手动粘贴 Cookie 兜底
- WorkManager 后台同步（应用被系统杀死后仍可定时同步）
- 桌面小组件、长按快捷方式
- 应用内 APK 下载与系统安装器拉起、安装权限引导

### macOS / Linux（实验性）

- 已包含 Flutter runner、托盘、关闭到托盘、自启动（LaunchAgent / autostart .desktop）和窗口状态记忆。
- 通过 `.github/workflows/desktop-linux-macos.yml` 手动构建，产物为 GitHub Actions artifact。
- 尚未签名 / 公证，也未纳入正式 Release；欢迎在 issue 中反馈平台问题。

## 安装

### Android

从 [Releases](https://github.com/StarryCognet/quotaroom/releases/latest) 下载 APK 后直接安装（需允许「安装未知来源应用」），或：

```bash
adb install -r QuotaRoom-v2.5.0.apk
```

要求：Android 7.0+（minSdk 24），无需电脑常驻。安装后启动器名称是 **QuotaRoom**。

### Windows

从 [Releases](https://github.com/StarryCognet/quotaroom/releases/latest) 任选一种：

| 形态 | 文件 | 使用方式 |
| --- | --- | --- |
| 安装版 | `QuotaRoom-v2.5.0-windows-x64-setup.exe` | 双击安装，默认装到 `%LOCALAPPDATA%\Programs\QuotaRoom`，创建开始菜单 / 可选桌面快捷方式，可在「应用和功能」卸载；不需要管理员权限 |
| 便携版 | `QuotaRoom-v2.5.0-windows-x64.zip` | 解压到任意目录，运行 `QuotaRoom.exe`；更新时解压覆盖 |
| 单文件 | `QuotaRoom-v2.5.0-windows-x64-single.exe` | 只有一个 exe，双击后先自解压到临时目录再启动；首次启动可能多等几秒 |

要求：Windows 10/11 x64。三种形态共用 `%APPDATA%\StarryCognet\QuotaRoom` 下的数据库和凭证，切换形态不会丢数据。安装版卸载不会删除这份用户数据。

> Windows 可执行文件暂未做代码签名，SmartScreen 可能提示「未知发布者」，可选择「更多信息 → 仍要运行」。为了实现 Windows Toast，应用会在当前用户注册表登记 AppUserModelId（`HKCU\Software\Classes\AppUserModelId`）。

从源码构建时，产物位于：

```
build/app/outputs/flutter-apk/app-release.apk      # Android
build/windows/x64/runner/Release/QuotaRoom.exe     # Windows 原始构建
dist/QuotaRoom-<version>-windows-x64-*.zip/.exe    # Windows 三种分发形态
```

## 登录

### Android：内置浏览器

1. 打开 App，点「立即登录」；
2. 在内置 WebView 中完成 opencode.ai 控制台登录（Google / GitHub / 邮箱）；
3. 登录成功后会读取 `__Host-console_session` 并自动返回；
4. 首次登录会在后台全量同步最近约 30 天明细（服务端只保留 30 天）。

### Windows：系统浏览器 + 粘贴 Cookie

1. 点「在浏览器中登录」，系统浏览器会打开 opencode.ai；
2. 完成登录后，打开开发者工具 → Application / 存储 → Cookies → `https://opencode.ai`；
3. 复制 `__Host-console_session` 的值；
4. 回到 QuotaRoom，在对话框中粘贴 `__Host-console_session=st_...` 或直接粘贴 `st_...` 并确认。

### 任意端：手动 Cookie

如果内置浏览器 / 系统浏览器流程无法完成（网络、2FA、风控等），使用「粘贴 Cookie 登录」：

1. 在电脑浏览器登录 <https://opencode.ai>；
2. 打开开发者工具 → Application/存储 → Cookies → `https://opencode.ai`；
3. 复制 `__Host-console_session` 的值；
4. 在 App 中粘贴 `__Host-console_session=st_...` 或直接粘贴 `st_...`。

> Cookie 等同于账号会话凭证，请勿分享。App 只把它用于请求 opencode.ai 官方接口。

### 其他厂商：API Key

登录页（或账号页添加账号）选择「添加其他厂商（API Key）」：

1. 选 **OpenKodo**：在 Console → API keys 创建 `ok_live_...` Key，粘贴即可读取 5 小时 / 7 天 / 本月额度。
2. 选 **Command Code**：在 Studio → API keys 创建 Key（CLI 与 API 共用），粘贴后读取月度额度与 5 小时 / 每周窗口。
3. **OpenDesign Go**：目前只能查看套餐档位，实时额度请在 [Cloud 控制台](https://go.open-design.ai/console) 查看。

> API Key 同样只保存在本机安全存储；额度请求为只读，不会创建密钥、修改套餐或产生费用。

## 从源码构建

通用环境：Flutter 3.47+、Dart 3.13+。

### Android

需要 JDK 17、Android SDK：

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

产物：`build/app/outputs/flutter-apk/app-release.apk`。

> GitHub Actions 通过 `QR_KEYSTORE_*` Secrets 使用固定 release keystore 签名。本地直接构建时若未设置这些环境变量，会回退到 debug 签名，仅适合本地安装测试。

### Windows

需要 Visual Studio Build Tools（Windows 10/11 SDK +「使用 C++ 的桌面开发」+ **ATL** 组件）。打安装版还需要 [Inno Setup 6+](https://jrsoftware.org/isdl.php)，打单文件版需要 [7-Zip](https://www.7-zip.org/)。

```bash
flutter pub get
flutter analyze
flutter test
dart run tool/windows_plugin_links.dart   # 仅在未开启开发者模式时需要
flutter build windows --release

# 生成三种分发形态到 dist/
powershell -ExecutionPolicy Bypass -File tool/package_windows.ps1 -Version 2.4.0
```

也可以只打某一种：

```bash
powershell -ExecutionPolicy Bypass -File tool/package_windows.ps1 -Version 2.4.0 -SkipInstaller
powershell -ExecutionPolicy Bypass -File tool/package_windows.ps1 -Version 2.4.0 -SkipSingleFile
```

产物：

```
build/windows/x64/runner/Release/QuotaRoom.exe          # Flutter 原始构建
dist/QuotaRoom-2.4.0-windows-x64-setup.exe              # 安装版
dist/QuotaRoom-2.4.0-windows-x64.zip                    # 便携版
dist/QuotaRoom-2.4.0-windows-x64-single.exe             # 单文件版
dist/SHA256SUMS-windows.txt                             # 三者校验和
```

打包脚本自动查找 Inno Setup 和 7-Zip；装在非默认路径时用 `-Iscc <ISCC.exe>` / `-SevenZip <7z.exe>` 指定。

> Flutter 在 Windows 上通过符号链接引用插件。开启「设置 → 开发者选项 → 开发人员模式」后 Flutter 会自动创建；未开启时先运行 `tool/windows_plugin_links.dart`，它用目录联接（junction）完成同样的工作。仓库同时包含 macOS / Linux runner，因此在 Windows 上构建前尤其需要这一步。若终端里有全局 `CL` 环境变量，构建前请临时移除，避免 MSVC 参数被污染。

### macOS / Linux（实验性）

需要 Flutter 3.47+ 和平台工具链：

```bash
# macOS
flutter build macos --release

# Ubuntu / Debian（需要 GTK 3、libsecret、libnotify、libsqlite3、libayatana-appindicator）
sudo apt-get install -y libgtk-3-dev libsecret-1-dev libnotify-dev   libsqlite3-dev libayatana-appindicator3-dev
flutter build linux --release
```

也可以在 GitHub Actions 中手动运行 `Desktop Linux / macOS` workflow，下载未签名产物。

## 开发预览（演示数据）

不需要真实账号即可查看所有页面：

```bash
# Android
flutter run -t tool/preview.dart -d <device>

# Windows
flutter run -t tool/preview.dart -d windows
```

该入口会创建一个临时演示库（`quotaroom_preview.db`），每次启动重新生成约 300 条模拟用量记录，与正式库 `quotaroom.db` 完全隔离。

## 项目结构

```
lib/
  core/            主题色板、中英文案、格式化、平台能力判断
  data/            opencode API 客户端、SQLite、同步、配额、汇率
  state/           AppState（ChangeNotifier）
  ui/              登录、导航、图表、开源许可页与通用组件
  ui/prism/        FlClash 风格 prism_ui 外壳、首页、登录页与 glyph 集
android/           MainActivity 中的 HttpOnly Cookie 原生桥
windows/           Windows runner（QuotaRoom.exe、图标、版本信息）
  installer/       Inno Setup 安装版脚本与简体中文语言文件
  sfx/             7-Zip SFX 单文件配置与 LZMA SDK 模块
macos/             macOS runner（未签名）
linux/             Linux runner、.desktop 与图标安装规则
tool/preview.dart  仅开发用的演示数据入口
tool/windows_plugin_links.dart  无开发者模式时的 Windows 插件目录联接
tool/package_windows.ps1        生成 zip / setup.exe / single.exe 三种形态
test/              API 解析、聚合口径、同步引擎、更新解析测试
assets/
  icon/            QuotaRoom 容量罐图标（PNG + 源 SVG）
  LICENSE          App 内展示的 GPL-3.0 全文 + 第三方声明
THIRD_PARTY_NOTICES.md  上游 MIT、FlClash / prism_ui 与依赖许可说明
```

关键移植来源：

- `app/opencode_api.py` → `lib/data/opencode_api.dart`
- `app/db.py` → `lib/data/*_repository.dart`（增加 `created_ms` 列，避免依赖 SQLite 的时区解析）
- `app/server.py` 的同步算法 → `lib/data/sync_service.dart`
- `app/web/app.js` 的文案与交互 → `lib/core/i18n.dart` + `lib/ui/`
- `app/web/style.css` 色板 → `lib/core/theme.dart`

## 验证

- `flutter analyze`：无问题
- `flutter test`：58 项测试全部通过（Cookie 规范化、go/status 与 request-logs 解析、401、聚合口径、Key 聚合、分页、去重、裁剪、增量游标、配额缓存、更新附件解析、工作区账号拆分、同步租约、v1→v3 数据库迁移、并发设置写入、筛选导出）
- `flutter build windows --release`：构建成功，生成 `QuotaRoom.exe`
- `tool/package_windows.ps1`：便携 zip 构建成功；安装版 / 单文件版需要 Inno Setup + 7-Zip，当前机器未安装，本轮只验证了 zip；CI 已加入自动安装这两个工具的步骤
- Windows 实机验证：启动、浏览器登录 + Cookie 回填、Windows 凭据存储、FFI SQLite 建库、首次全量同步
- prism_ui 全页面实机验证：可折叠桌面侧栏、移动悬浮 dock（内容可滚到 dock 下方）、`首页 / 统计 / 记录 / 账号 / 设置` 切换与页面滑动动画、bento 首页、squircle 卡片、浅色 / 深色主题、prism 登录页与 Cookie 表单、记录三 Tab 与子 Tab 动画、Key 下钻、账号菜单、设置分组、关于 / 许可页、prism 对话框 / 菜单 / 表单 sheet、自定义 CustomPainter 图表，以及页面滑动 / 子 Tab / 路由 / 卡片 / 数值 / 进度条动画
- Windows Toast 通知初始化无报错；桌面「另存为」导出、剪贴板摘要与按平台分流的更新流程已实现
- Android：`flutter build apk` 构建成功；当前环境没有 Android 设备 / 模拟器，v2.4.0 的 Android 运行时未复测。v2.1.1 的登录、WebView、五个 Tab、Key 用量、滑到底加载、深色模式、中英切换、模型筛选、开源许可页均已在 Android 15 x86_64 模拟器实测；Android 构建由 CI 继续覆盖

## 已知限制

- Windows 不使用内置 WebView 登录，需要系统浏览器 + 粘贴 Cookie；这是 Windows 上没有等价 HttpOnly Cookie 桥的取舍。
- 关闭到托盘默认开启，进程隐藏后同步与提醒继续；从托盘菜单“退出”后才会停止。开机自启动使用当前用户 Run 键，可在设置 → 桌面集成中关闭。
- Windows Toast 点击后会唤醒窗口；应用内会保存最近通知历史，但未打包为 MSIX 时无法从系统层面撤销已弹出的通知。
- Windows 可执行文件暂未做代码签名，SmartScreen 可能提示「未知发布者」；安装版、便携版、单文件版都如此。
- Windows 应用内更新优先下载安装版并静默升级；便携版 / 单文件版用户仍建议到 Release 页面手动替换。更新包会校验 SHA-256，但可执行文件尚未代码签名。
- 单文件版是自解压启动器，首次启动需要先解压 Flutter 运行时（约 30 MB），因此比便携版慢几秒；它不是真正的单二进制 Flutter 应用。
- v2.3.0 的桌面 / 移动页面、弹窗与图表均已迁移；趋势图、柱状图、环形图和 sparkline 改为 prism 配色 + CustomPainter，不再依赖 fl_chart 或 Material 页面组件。
- prism_ui 目前为 0.1.2，版本较新；如遇组件行为变化，可以回退到 Flutter widgets 实现，页面结构不受影响。
- 登录仍是最脆弱环节：opencode.ai 改登录页或 Cookie 策略时需要同步调整；粘贴 Cookie 兜底始终可用。
- 官方明细接口只保留 30 天，超过 30 天的数据只能依赖本机历史累积。
- macOS / Linux 已有 runner 和手动 CI 构建工作流，但没有签名、公证和正式 Release；当前正式支持平台仍是 Android + Windows。
- 同一 Cookie 的不同工作区会拆分为独立账号；重新登录到不同工作区时会先询问，不会自动合并历史。
- Command Code 的额度接口来自官方 CLI 使用的内部端点，尚未用真实 Key 做端到端验证；若返回 401，请确认 Key 来自 Studio → API keys。
- OpenDesign Go 没有公开的额度查询接口，桌面端只展示套餐，实时额度请到 Cloud 控制台查看。

## 隐私

- 用量数据保存在本机 SQLite：Android 应用数据库目录；Windows `%APPDATA%\StarryCognet\QuotaRoom\quotaroom.db`。
- 会话 Cookie：Android 使用 `flutter_secure_storage`（Android Keystore）；Windows 使用 Windows 凭据管理器保存密钥 + AES-GCM 加密文件。
- 除 opencode.ai 官方接口、汇率接口 `open.er-api.com` 和 GitHub Release 更新检查外，不向任何第三方发送数据；更新检查只读取版本信息。
- Android 已关闭自动备份（避免恢复后 Keystore 解密失败）；Windows 安装版 / 便携版 / 单文件版共用 `%APPDATA%\StarryCognet\QuotaRoom`，删除安装目录与该数据目录即可清除本地数据（安装版卸载不会自动删数据）。单文件版只在启动时把运行时解压到系统临时目录，退出后自动清理。Windows Toast 会在 `HKCU` 下登记 AppUserModelId，不涉及系统级修改。
- 桌面端导出的 CSV / 备份文件只写入你选择的路径，不包含登录凭证。

## 开源许可

本项目 **v2.3.0 起按 GNU General Public License v3.0（GPL-3.0）** 开源；v2.2.0 及更早版本仍为 MIT。完整 GPL 文本见 [LICENSE](LICENSE)，并作为 `assets/LICENSE` 打包进 App；App 内「关于 → 开源许可」可查看 GPL 全文与第三方声明。

- 上游 GoGauge 代码保留 MIT 许可与版权声明，MIT 全文见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。
- FlClash / prism_ui 界面组件按 GPL-3.0 使用，版权归 chen08209 and contributors。
- 由于 GPL-3.0 的 copyleft 性质，分发本项目的修改版时需要按 GPL-3.0 提供对应源码，并保留上游 MIT 与 FlClash / prism_ui 的版权声明。
- 你可以 fork、修改、改名再发布，但请避免暗示官方背书。

## 致谢

- 上游项目：[yphyphyph/opencode-go-gauge](https://github.com/yphyphyph/opencode-go-gauge)（MIT）
- UI 设计系统：[chen08209/prism_ui](https://github.com/chen08209/prism_ui)、[chen08209/FlClash](https://github.com/chen08209/FlClash)（GPL-3.0）
- 数据与接口：<https://opencode.ai>
- 图表：prism 配色 + 自定义 CustomPainter
- 桌面 SQLite：[sqflite_common_ffi](https://pub.dev/packages/sqflite_common_ffi) / [sqlite3](https://pub.dev/packages/sqlite3)

## 相关仓库

- 本仓库：<https://github.com/StarryCognet/quotaroom>
- 前身（GoGauge Mobile v1.0.0）：<https://github.com/StarryCognet/gogauge-mobile>
- 上游桌面版：<https://github.com/yphyphyph/opencode-go-gauge>
