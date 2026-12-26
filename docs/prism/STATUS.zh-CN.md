# PiliPlus-UwU · Prism UI 接入与验证

从 [PiliPlus-UwU 1a27f52](https://github.com/Hotsteel2901/PiliPlus-UwU/commit/1a27f52efac75314d83c0da22b2d06aa7f26f4d2) 合并 [PiliPlus 8800b6e](https://github.com/bggRGjQaUbCoE/PiliPlus/commit/8800b6e05ae68101b538487fe441999dc9878062) 的 22 个提交。保留 Prism UI 0.2.0、UP 主头像跳转和桌面端适配，接入上游的音频下载、合集分 P 缓存和账号自动刷新。

上次从 [PiliPlus-UwU 150e83b](https://github.com/Hotsteel2901/PiliPlus-UwU/commit/150e83bbd3775acd1d40f4346c2be8e266839e61) 合并 [PiliPlus 72422c2](https://github.com/bggRGjQaUbCoE/PiliPlus/commit/72422c23d816e7d0b227f43f8917b04a1e2c2dd2) 的 34 个提交。保留视频按压、封面转场、预测性返回、自定义导航顺序和角标，并接入上游拆分后的音频控制器与新版视频、直播布局。

## 设置 → Prism UI

点击预览中的图标或拖动底栏可以试用。预览中的搜索只显示反馈，主界面底栏的搜索会打开真实搜索页。所有设置都可以通过设置搜索找到，修改立即生效。

<img src="previews/prism-settings.png" width="340" alt="Flutter Impeller 测试渲染的 Prism UI 设置页，底栏选中动态，开启超清折射和快捷搜索"/>

- **悬浮底栏**沿用原外观设置的存储键。开启后，手机竖屏多标签布局可以拖动切换。重复点击当前标签保留回顶、刷新逻辑。侧边栏、单标签布局不显示底栏，空间不足或文字过大时自动切换布局。
- **液态玻璃**默认开启，作用于移动端悬浮底栏和支持的分段控件。**超清折射**单独控制 Ultra 画质，默认使用标准画质。高对比度、辅助导航或减少动态效果会关闭玻璃。
- **底栏快捷搜索、图标弹跳、分区变色**可分别开启。快捷搜索放在用户原有标签之后，退出搜索仍回到原标签。分区按当前顺序循环使用三种主题色。
- **指尖光晕、卡片翘板、卡片触感**沿用原有视频按压手势。前两项随抬手、取消或拖动滚动复位。触感遵循全局震动设置。
- **极光背景**在共享页面表面使用主题色渐变，保留自定义底色和高对比度页面。

七项附加功能初始均关闭。预览来自 Linux Flutter 测试引擎，尚未在手机上测量真实播放、玻璃功耗或系统手势帧率。

## 上游与授权

- [concord-net/FlClash · 3a20990](https://github.com/concord-net/FlClash/tree/3a209900f81149df978c3daa5052bc05b38975d1) 的 [子模块声明](https://github.com/concord-net/FlClash/blob/3a209900f81149df978c3daa5052bc05b38975d1/.gitmodules) 将 `plugins/prism_ui` 指向 [chen08209/prism_ui · cae9a43](https://github.com/chen08209/prism_ui/tree/cae9a43572bddb9b20b9350ef7fde3f434a758c7)，本次将内置库更新到 [9e72834](https://github.com/chen08209/prism_ui/commit/9e728349ffc6c33b910be5fe602f8060d8cdc590)，版本号更新为 **0.2.0**。
- 以本地路径引入 [third_party/prism_ui](../../third_party/prism_ui)。保留全部库、着色器、测试、许可证及原作者标注。PiliPlus 和 Prism 使用 GPL v3；合并版本继续按项目原 GPL v3 许可提供源码。其他原有条款仍适用于相应部分；再分发二进制时须提供版本对应源码和构建说明。
- [NOTICE.pili](../../third_party/prism_ui/NOTICE.pili) 记录焦点透传、自定义图标、角标、底栏操作和触感开关等本地扩展。另含 Google HCT 的 Apache 2.0、Flutter 涟漪着色器的 BSD 3-Clause，以及形状、长列表、可调整导航区的 MIT 归属。许可已加入 LicenseRegistry 和「关于 → Prism UI · 开源许可」，离线可读。
- 不引入 FlClash 的 VPN、配置、网络、账号逻辑、Logo、图标集或字体。没有把其产品功能当成 UI 依赖。演示 CJK 字体由测试宿主提供，不打进 APK 或源码。

## 接入范围

[逐页矩阵](COVERAGE.zh-CN.md) 由 `tool/prism_coverage.py` 生成：71 个声明路由、51 处手动建栈、13 处返回拦截 / 本地历史、42 处卡片交互，合计 1,685 个共享 UI、容器和转场调用点，分布在 321 个应用文件。数量是静态调用计数，不是测试覆盖率，也不意味着 71 个页面全都在设备上逐一操作过。

| 入口 | 实际替换 / 接入 | 当前证据 |
|---|---|---|
| 主界面、首页、推荐、分区、排行榜 | Prism 导航 Dock / NavigationBar / Sidebar，保留自定义顺序、徽标、重复选择及紧凑模式；卡片采用统一按压与封面 | 真实 VideoCardV、VideoCardH；窄屏、宽屏、重复视频、滚动复位 |
| 动态、转发、相关推荐、直播、私信 | 共享按压、发起实例、封面注册、局部音视频主题；嵌套命中仅最内层缩放 | 代码映射与嵌套交互测试；非直播账号实测 |
| 搜索、UP 主、收藏、历史、稍后再看、下载 | 统一栏、列表、输入框、菜单、分组、弹窗与多选守卫 | 实际搜索页、历史页；远端数据与结果页用夹具。历史多选取消不清空，确认退出多选；54 秒续播参数为 54,000 毫秒 |
| 播放器、直播间 | 双向裁切、真实封面快照、首帧等待、错误 / 重试、锁定和全屏守卫，原有播放器和弹幕栈保留 | 首帧、失败、复用、销毁、横屏和换父节点测试；真实流、HDR、硬解和系统小窗待验 |
| 设置、登录、表单 | Prism 分组、列表行、开关、选项、文本、密码、校验与确认对话框 | 真实设置 → 隐私 → 账号模式、横屏、320 宽 / 1.45 倍文字 / 高对比、真实登录页密码和短信切换；未发验证码、未登录 |
| 浮层、菜单、返回 | Prism FloatingDialog / AlertDialog / AnchoredPopupRoute / Sheet；保持类型、取消和调用方主题；SmartDialog 弹层登记根页面的返回占用 | 弹层取消、返回值、阻断及 onBack，原生手势通道开始 / 进度 / 取消 / 提交注入 |

共享层在 [lib/common/prism](../../lib/common/prism/)。Prism Theme、MeasureScope、ViewScope、Surface、BannerHost、LiquidGlassScope / Host 与应用的动态色、强调色、夜间色、局部强制暗色和缩放同步。减少动态效果、高对比或辅助导航下避免玻璃；侧栏和底栏按可用面积降级。保留媒体纹理、WebView、富文本、拖动控制、原生键盘、Scaffold 抽屉及透明 Material 宿主。含独立拖动控制器的底部面板采用 Prism 表面和 Flutter 的原有拖动路由，避免双重手势。并非用名字相似的控件强行替换底层机制，也不声称移除了全部 Material 依赖。

### 视频交互

1. 点击按下以弹簧趋近 0.958；抬手、取消或离开触摸阈值时从当前位置和速度续接。拖拽不抢滚动，保留长按、多选、双击及右键。减少动态效果时不采样、不缩放。
2. 每次点击用一次性实例令牌跨异步 CID 查询，不按 BV 号配对，不需要全局 Hero 标签。同页仅最后未领取请求能进入；已入栈的页各自持有弱引用和有上限的封面快照，路由释放时释放图像。封面截图最长边至多 960 像素，不再请求一次网络图片。
3. 卡片外框和封面分别按原位置、圆角与播放器布局变换，内容以播放器为锚点。手势后退复用同一条路径。视频控件、字幕、错误操作在海报之上；首帧回调只完成一次的复用控制器还要检查新源视频输出参数。失败或最长 6 秒回落到播放器自己的界面，不延迟播放请求。
4. 首次进入的深链、无图、回收、换数据、刷新、离屏、替换路由、无法截图或目标不存在时不飞向其他同名卡片；退回普通页面过渡或淡出。已显示首帧的播放器旋转或重挂时不重盖旧海报。未声称跨视频切换、悬浮窗或源页已不存在时仍精确回原位。

### Android 返回

Manifest 开启 `android:enableOnBackInvokedCallback`。GetX 默认的 Android 缩放并不完全走应用主题，因此声明和手动路由使用 `PiliRoute` 与 Prism 的 CardRouteMixin。最上层 ModalRoute 接管 Flutter 的预测性返回事件；它会校验当前页面、拦截状态、局部历史以及覆盖层。手势进度即使到 100% 也不等于提交。取消通过弹簧回到原页面；提交从手指松开处继续，不先跳回 100%。连续手势不应穿透两页。

需要先处理控件锁、全屏、小窗、网页后退、选择模式、非首 Tab、嵌入面板和 SmartDialog 的场景只预览局部返回动作，取消不执行它们；提交按原有优先级处理。首页无拦截时由 Android 决定返回桌面，保留用户的直接退出偏好。系统旧返回键、Esc 和鼠标后退保留路径。普通 Android 路由不再额外挂第二个预测性返回观察器，避免重复提交。

参考：[Android 预测性返回](https://developer.android.com/guide/navigation/custom-back/predictive-back-gesture)、[Flutter 迁移说明](https://docs.flutter.dev/release/breaking-changes/android-predictive-back)、[Flutter 官方转场 API](https://api.flutter.dev/flutter/material/PredictiveBackPageTransitionsBuilder-class.html)。实现按本工程锁定版 SDK 的 WidgetsBinding 和 TransitionRoute 代码核对。

## 本次验证（上游 8800b6e）

- 在 Linux 上使用 Flutter 3.50.4，静态分析没有错误或警告，另有 60 条信息级提示。Android 补丁 40 项，Linux、Windows、macOS 补丁各 36 项，均已校验。
- 常规测试中 Prism UI 通过 617 项，跳过 6 项需要着色器支持的测试。应用测试发现首次读取账号 ID 前注销会崩溃，修复后复跑全部 94 项应用测试通过。
- Impeller 复跑应用 Prism 测试和液态玻璃宿主测试，80 项通过，覆盖上述 6 项。跳过 1 项已由常规渲染器验证的回退测试。
- 账号刷新使用模拟响应。未验证真机登录、封面裁剪上传或实际下载。

## 上次验证（1a27f52）

- 常规 Flutter 测试共 694 项通过（应用测试 77 项 + Prism UI 测试 617 项），另有 6 项要求着色器支持的玻璃测试跳过。
- 使用 Impeller 复跑，66 项应用测试和 32 项玻璃宿主测试通过，包括上述 6 项。仅跳过常规引擎已覆盖的无着色器分支。
- 静态分析没有错误或警告，保留 64 条上游/历史信息级提示。Android（35 项）与桌面端（31 项）补丁、路由清单、设备日志解析器自检以及 Linux 桌面端构建（`flutter build linux --debug --no-pub`）均通过。

应用测试覆盖设置键兼容、开关联动、快捷搜索、重复选择、窄屏与高对比度回退、按压效果复位和触感调用。上方设置页由 Impeller 渲染。设置测试使用 Hive 的内存后端。投屏回归测试验证 dlna_dart 0.1.4 的旧设备路径解析。

## 旧版验证记录（150e83b）

以下数据、构建和三张截图属于上次集成，不能用于推断本次手机性能或 APK 状态。

<p>
<img src="previews/feed.png" width="31%" alt="旧版视频卡"/>
<img src="previews/history-select.png" width="31%" alt="旧版观看历史多选"/>
<img src="previews/settings.png" width="31%" alt="旧版设置分组"/>
</p>


- GitHub 原基线：分析 38 条 info，0 错误和 0 警告；应用测试 27 通过、2 失败。两项失败均由删除账户夹具读取未初始化的 GStorage.setting 引发。仅给夹具注入固定测试设备号，没有修改账户删除逻辑或删测试。
- 迁移后：应用套件 **61/61**（含 32 项 Prism 迁移测试）；flutter analyze --no-pub --no-fatal-infos 退出 0，仍为 38 条 info、0 错误、0 警告，文件 / 规则计数与基线一致。若保留默认的 fatal-infos，旧 info 仍会影响退出码。首次按上游原版测试运行 Prism，437 通过，1 项依照上游 `ui.ImageFilter.isShaderFilterSupported` 互斥条件由引擎跳过；没有手工排除失败项。
- 补跑 Impeller：32 项应用迁移测试与原版 LiquidGlassHost 文件合计 56 通过、1 条渲染器互斥条件自动跳过。常规引擎跑到了无 Impeller 的重绘分支，Impeller 跑到了上次未执行的中间轮廓一致性分支。两个卡片入口在这次复跑中也均实现返回前后 PNG 字节一致。它验证的是 Linux 上的 Flutter 测试引擎，不是 Android 设备。
- Prism 全套双后端复验：常规引擎、Impeller 各 **437 通过、1 条按引擎条件自动跳过**。两次共同覆盖全部 438 项，不是单次跑完 438 项。第一次跑全量 Impeller 时，液态玻璃裁切测试在着色器触发的重绘完成前同步采图，触发了 debugNeedsPaint 断言。在 `third_party/prism_ui/test/widgets/liquid_glass_test.dart` 两处采图前等待重绘完成（`pumpAndSettle`），没有改变像素断言、路径或跳过条件。验收包保留修正前的失败记录及修正后两份完整结果。
- 源码一致性：Prism 着色器和其余测试文件均与上游逐字节相同，库代码仅六个带日期说明的文件有变动。上述测试时序调整不进入 APK。上游自动生成的 models.freezed.dart 第 230 行自带两个行尾空格；保持生成物未改，git diff --check 仅报告这一处，应用补丁时无需做空白修复。
- APK：**PiliPlus-UwU-Prism-arm64-debug.apk**，102,693,991 字节；版本 2.2.1+1，包名 com.example.piliplus.debug，minSdk 24、targetSdk 37，Android Debug v2 签名。SHA-256：7b50cd0740639b7c4942efc5f54d4c7946a67cd6b6dfe3d3adc3bd03f629f06b。验证签名、ZIP 完整性、Manifest、原生库、两份 Prism shader、离线许可。Debug 签名仅供测试，不可当作生产更新包，不能覆盖其他签名的同包名构建。
- 视觉采样：亮色竖卡与暗色横卡各 180 帧，Flutter Widget 虚拟时钟每秒采样 60 次；双循环 MP4 6 秒、360 帧。封面为离线绘制，播放页的首帧用可控信号，不是视频解码实录。CSV 记录主机调用 `tester.pump` 的墙钟耗时，不等于手机 GPU 帧耗、掉帧率或实际 60 fps。两个入口各自的第 0 / 179 帧及进入前 / 返回后 PNG 均逐字节相同。主机 pump 耗时 P50 / P90 / P99 / 最大值：竖卡 0.728 / 3.838 / 11.666 / 12.243 ms；横卡 0.636 / 3.505 / 16.206 / 75.224 ms。
- 未验证：真实登录、账号写入、线上推荐 / 搜索、远端视频及弹幕、WebView 宿主历史同步、系统返回桌面、系统小窗、平台输入法、厂商 ROM、真机 GPU 开销；没有给 iOS、桌面端或其他 CPU 架构出包。

## 复现

使用干净、**专属**的 Flutter 3.50.4（fd84ba6db81a704a5cc59ea539c3ecc244c930b3，Dart 3.14.4）、Python 3.10+、Git、JDK 21、Android SDK 37、Build Tools 36/37、NDK 28.2.13676358、CMake 3.22.1。项目自身要求 Flutter SDK 和 material_ui 补丁。不要在日常 SDK 上执行上游的硬重置。以下为 Linux / Bash 示例；先准备好独立 SDK，路径可改。依赖下载需要网络。

```bash
export WORK="$HOME/PiliPlus-prism-toolchain"
export FLUTTER_ROOT="$WORK/flutter"
export PUB_CACHE="$WORK/pub-cache"
export GRADLE_USER_HOME="$WORK/gradle"
export PATH="$FLUTTER_ROOT/bin:$PATH"
flutter --version
flutter pub get --enforce-lockfile
python3 tool/prism_prepare.py --apply-in "$WORK"
python3 tool/prism_prepare.py
bash tool/prism_verify.sh
```

`prism_prepare.py` 默认只读。写入必须显式指定同时包含 SDK 和包缓存的隔离目录。它读取上游 `lib/scripts/patch.ps1` 的 Android（默认，Flutter 28 项、material_ui 11 项、cupertino_ui 1 项）或桌面端（`--platform linux|windows|macos`，Flutter 25 项、material_ui 10 项、cupertino_ui 1 项）清单，不运行 PowerShell，不重置或提交。`prism_verify.sh` 运行矩阵校验、设备解析器自检、非致命 info 分析、应用与 Prism 测试；省略最后的构建参数则只验证，传入 `--linux` 可验证 Linux 补丁并构建 Linux 调试包。在支持 Impeller 的测试宿主运行 `PILI_IMPELLER=1 bash tool/prism_verify.sh` 还会用该渲染器复跑迁移与 Prism 全套测试。

以下 Android 构建参数沿用上次记录，本次未生成 APK。资源紧张时可选用 `tool/prism_low_memory.init.gradle`，**仅供独立的 ARM64 调试构建**。测试环境采用项目指定的 AGP 9.1.0 / Kotlin 2.4.0 对齐插件构建脚本，JNI 和 app 只编 arm64-v8a。Gradle 9.5.0 使用同版本本地 bin 分发包，仓库 wrapper 保持官方 all URL。下例需使用全新的、独立的 GRADLE_USER_HOME；不适用于多架构构建，切换架构另用干净目录。Jetifier 仅略过不含 Java 字节码的 ARM64 Flutter 调试引擎 JAR。

```bash
mkdir -p "$GRADLE_USER_HOME/init.d"
cp tool/prism_low_memory.init.gradle "$GRADLE_USER_HOME/init.d/"
cat >>"$GRADLE_USER_HOME/gradle.properties" <<'PROPS'
org.gradle.jvmargs=-Xmx952m -XX:MaxMetaspaceSize=572m -XX:+UseSerialGC -XX:ActiveProcessorCount=3
org.gradle.workers.max=1
org.gradle.daemon=false
org.gradle.parallel=false
kotlin.compiler.execution.strategy=in-process
android.jetifier.ignorelist=arm64_v8a_debug-.*[.]jar
PROPS
flutter build apk --no-pub --debug --target-platform android-arm64
```

### 复现视觉样本与设备验证

```bash
export PILI_FONT=/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc
export PILI_CAPTURE="$PWD/build/prism-evidence"
export PILI_SEQUENCE="$PWD/build/prism-sequence"
flutter test --no-pub --concurrency=1 test/prism
bash tool/prism_preview.sh
# 可选：在支持 Impeller 的测试宿主上补跑互斥的着色器分支。
unset PILI_SEQUENCE
export PILI_CAPTURE="$PWD/build/prism-impeller"
flutter test --no-pub --enable-impeller --concurrency=1 test/prism third_party/prism_ui/test/widgets/liquid_glass_host_test.dart
```

实际 Android 帧时间须另用 Profile 包。先在独立测试设备安装并手动进入不含私人信息的页面，确认包名和点击坐标，使用 API 34+ 手势导航。以下脚本只在加 `--run` 后发出点击 / 左右手势并保存屏幕，默认不装应用、不改系统设置、不登录。录屏会影响计时，分开运行。若设备不能注入系统边缘手势，按同样路径手动完成并比对截图。

```bash
flutter build apk --profile --target-platform android-arm64 --no-pub --dart-define=PILI_MOTION_LOG=true
python3 tool/prism_device_smoke.py --self-test
# 示例坐标，按设备封面位置修改。Profile 下替换为实际包名。
python3 tool/prism_device_smoke.py --run --name history --package com.example.piliplus.debug --tap 320 510 --edge left --hz 120
python3 tool/prism_device_smoke.py --run --name search --package com.example.piliplus.debug --tap 320 510 --edge right --hz 120 --record
```

设备报告只保留该进程新增的数值帧探针行，输出 build / raster / totalSpan 分位数及超预算计数。未启用探针则明确显示无数据。建议分别检查推荐、搜索、动态、收藏、历史、UP 主、分区、直播、同一视频多卡、快速连续点击、弱网错误、旋转、全屏、锁定、系统小窗、网页历史、用户切换与减少动画；对照「原位置 → 进入 → 取消中间 / 结束 → 确认中间 / 结束」六张图，并确认没有意外跳页、重复清空选择、被浮层遮挡或闪出旧帧。
