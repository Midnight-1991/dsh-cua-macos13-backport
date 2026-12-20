# DSH Computer Use helper — macOS 13 backport (unofficial)

> 非官方社区补丁，与 DeepSeek 官方无关；未获官方认可。  
> Base package: `@deepseek-ai/dsh-cua-macos@0.3.0-rc.4`（MIT）。  
> Tested: 2026-12-20, macOS 13.7.8 (22H730), MacBookPro14,2, x86_64.

DSH 0.3.0-rc.4 内置的 Computer Use helper 是 macOS 14.0 目标构建（`LC_BUILD_VERSION minos 14.0`），
在 macOS 13 上启动即因缺少 Swift 符号而崩溃。本仓库是让同一套 helper 在 macOS 13 上编译并运行的
最小源码回移补丁，以及作者在本机验证的记录。

这是**补丁仓库**：不包含官方源码全文、编译产物、macOS SDK 或 Swift 工具链。请将
`patches/cua-macos13.patch` 应用到官方 npm 包的 `native/` 源码上。

English summary: An unofficial, minimal source backport that makes the DeepSeek Harness
Computer Use helper (from `@deepseek-ai/dsh-cua-macos@0.3.0-rc.4`) build and run on
macOS 13. The repository contains only the patch, build notes, and verification evidence.

## 验收结果（本机实测）

- `cua.getCapabilities()`：`platform: macos`，`permissions.accessibility: true`，
  `permissions.screenRecording: true`，`sessionLocked: false`。
- `cua.listApps()`、`getWindows`、`getAccessibilityTree`、`screenshot`、`invoke`、`click` 均通过。
- 测试窗口 bounds 460×328，截图 920×656（2×）；对「增加计数」按钮 `invoke` 后计数 `0 → 1`，
  窗口定向 `click` 后 `1 → 2`。
- 回移后未再出现新的 `dsh-cua-native-*.ips` 崩溃报告。

细节和脱敏记录见 [docs/verification.md](docs/verification.md)；截图见
[evidence/cua-test-window.webp](evidence/cua-test-window.webp)。

## 修改内容

相对 `@deepseek-ai/dsh-cua-macos@0.3.0-rc.4/native` 的改动（完整 diff 见
[patches/cua-macos13.patch](patches/cua-macos13.patch)）：

| 文件 | 改动 |
| --- | --- |
| `Package.swift` | `platforms` 改为 macOS 13；`swiftLanguageModes` 改为 `.v5`（Swift 6.0.3 编译器，但放松严格并发检查） |
| `Info.plist` | `LSMinimumSystemVersion` 14.0 → 13.0 |
| `Sources/CuaNative/WindowCapture.swift` | 移除 `ScreenCaptureKit` / `SCScreenshotManager`，改用 `CGWindowListCopyWindowInfo` + `CGWindowListCreateImage`；校验窗口 PID、bounds、图片宽高与比例，失败返回 `WINDOW_UNAVAILABLE` / `WINDOW_CHANGED`；保留取消与 PNG 编码逻辑 |
| `Sources/CuaNative/PermissionGuide.swift` | `CADisplayLink` / `NSView.displayLink` 改为主 RunLoop 60 Hz `Timer`；Timer block 的 `MainActor.assumeIsolated` 改为 selector-based 定时器 |
| `Sources/CuaNative/ExternalInputMonitor.swift` | CGEvent tap 回调中的 `MainActor.assumeIsolated` 改为 `Task { @MainActor in … }`，用 `@unchecked Sendable` 小结构投递事件 |
| `Sources/CuaNative/AXWorker.swift` | 删除自定义 `NativeSerialExecutor` / `unownedExecutor`（依赖 macOS 14 的 `ExecutorJob` / `SerialExecutor`），改用默认 actor 执行器 |

这些改动集中在 macOS 14 专属 API 与 Swift 6 严格并发检查；CUA 的 JSON 协议与对外 API 没有变化。

## 构建

### 需要你自己准备的组件

- 官方源码包 `@deepseek-ai/dsh-cua-macos@0.3.0-rc.4`（MIT）。
- **Swift 6.0.3** 工具链（本机用的是 swift.org 的 `swift-6.0.3-RELEASE-osx.pkg`）。
- 一套 **macOS 15.2 SDK**，以及可用的 Xcode / Command Line Tools。
- 这些 SDK 与工具链不随本仓库分发；请按各自许可获取，不要把 SDK 重新分发进仓库。

### 应用补丁

```sh
npm pack @deepseek-ai/dsh-cua-macos@0.3.0-rc.4
mkdir -p source && tar -xzf deepseek-ai-dsh-cua-macos-0.3.0-rc.4.tgz -C source
patch -p1 -d source/package/native < patches/cua-macos13.patch
```

### 编译

```sh
export PATH=/path/to/swift-6.0.3-toolchain/usr/bin:$PATH
export SDKROOT=/path/to/MacOSX15.2.sdk
cd source/package/native
swift build --configuration release --product dsh-cua-native --arch x86_64 -Xswiftc -use-ld=lld
```

构建时有两点本机遇到的坑：

1. Swift 6.0.3 会按需从 SDK 的 `.swiftinterface` 编译系统 Swift 模块，第一次可能要几十分钟，
   之后会缓存在 `.build/`。
2. SwiftPM 会向链接器传 `-no_warn_duplicate_libraries`；Xcode 13 的 `ld` 与工具链的
   `ld64.lld` 都不认识这个参数。若链接在这一步失败，可从 verbose 输出里取出 clang 链接命令，
   删掉该参数并改用 lld：

```sh
swift build --configuration release --product dsh-cua-native --arch x86_64 \
  -Xswiftc -use-ld=lld -v > build.log 2>&1 || true
python3 - <<'PY'
import subprocess
lines = open("build.log").read().splitlines()
cmd = next(l for l in lines if len(l) > 5000 and "/usr/bin/clang " in l)
cmd = cmd.replace(" -Xlinker -no_warn_duplicate_libraries", "")
cmd = cmd.replace("/usr/bin/clang ", "/usr/bin/clang -fuse-ld=lld ", 1)
raise SystemExit(subprocess.run(cmd, shell=True).returncode)
PY
```

产物在 `.build/x86_64-apple-macosx/release/dsh-cua-native`，应确认 `minos 13.0`：

```sh
xcrun vtool -show-build .build/x86_64-apple-macosx/release/dsh-cua-native | head
```

### 重新打包 app 并替换

从官方包里复制 `DSH Computer Use.app`，替换主可执行文件和 `Info.plist`，然后 ad-hoc 重签：

```sh
APP=$(find source/package/native/bin/darwin-x64 -maxdepth 2 -name 'DSH Computer Use.app' -type d | head -1)
mkdir -p dist && cp -R "$APP" "dist/DSH Computer Use.app"
cp .build/x86_64-apple-macosx/release/dsh-cua-native "dist/DSH Computer Use.app/Contents/MacOS/dsh-cua-native"
cp Info.plist "dist/DSH Computer Use.app/Contents/Info.plist"
codesign --force --sign - --options runtime --deep "dist/DSH Computer Use.app"
codesign --verify --deep --strict "dist/DSH Computer Use.app"
```

把打包好的 `DSH Computer Use.app` 复制到 DSH 运行时原先的 helper 路径
（`…/dsh-cua-macos/native/bin/darwin-x64/<bundle-digest>/DSH Computer Use.app`，先备份原 app）。
首次使用时需要在 DSH「插件 → 自动电脑操作 → 系统权限」里给 “DSH Computer Use” 打开
**辅助功能** 与 **屏幕录制** 权限；授权后重启 helper/DSH 再试。

## 已知限制

- **仅此版本**：补丁按 0.3.0-rc.4 的源码生成，其他版本可能需要重新适配。
- **只验证了 x86_64 / macOS 13.7.8**；其他 macOS 13 版本与 arm64 未验证。
- `swiftLanguageModes` 降为 `.v5`，严格并发检查被放松（编译会有 warning）。
- 截屏改为旧 `CGWindowList` API：最小化、其他 Space 或透明窗口可能返回
  `WINDOW_UNAVAILABLE`，不保证与 macOS 14 的 ScreenCaptureKit 行为完全等价。
- app-cast 实时预览/host 投屏 companion 仍为官方 macOS 14 构建，未处理。
- 未跑上游完整测试套件，未实测所有输入/权限组合；系统键鼠输入虽然后台能力标志可为 true，
  但本次没有做按键注入验证。
- 这是对 DSH runtime `node_modules` 的本地覆盖：**DSH 升级或重装会覆盖它**，需按补丁重做。
- 没有发布预编译二进制；app 的 ad-hoc 签名变化后，macOS 可能要求重新授予系统权限。

## 回滚

- 用备份的原官方 `DSH Computer Use.app` 覆盖回 runtime 原路径，或在 DSH 插件页关闭
  「自动电脑操作」。
- 清理系统授权（可选）：`tccutil reset Accessibility com.deepseek.harness.computer-use`。

## 许可与署名

- 本仓库的补丁与修改：MIT，Copyright (c) 2026 Midnight-1991。
- 上游 DSH / `dsh-cua-macos`：MIT，Copyright (c) 2026 DeepSeek。
- 部分 `Sources/CuaNative` 文件改编自 Cua Driver（MIT，Copyright (c) 2025 Cua AI, Inc.）。
- 完整许可见 [LICENSE](LICENSE) 与 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。
- 图标（Lucide，ISC）未包含在本仓库中。
