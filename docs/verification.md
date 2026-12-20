# Verification record

Date: 2026-12-20 (Asia/Shanghai)  
Host: macOS 13.7.8 (22H730), MacBookPro14,2, x86_64  
DSH: 0.3.0-rc.4  
Base: `@deepseek-ai/dsh-cua-macos@0.3.0-rc.4`  
Patched helper: ad-hoc signed, `LC_BUILD_VERSION minos 13.0`, executable SHA-256
`84f6a91e3bd956c9f3523989b66a665366b9c5b491d6c16a6a73dffb3daed6ce`.

## Why a backport was needed

The stock helper crashed on launch with a Swift symbol error. Its
`LC_BUILD_VERSION` was `minos 14.0`; the machine runs macOS 13.7.8, which
MacBookPro14,2 cannot officially upgrade to macOS 14. Crash reports appeared at
`~/Library/Logs/DiagnosticReports/dsh-cua-native-*.ips` (SIGABRT, symbol
missing).

## After installing the patched helper

`cua.getCapabilities()` returned:

```text
platform: macos
permissions: { accessibility: true, screenRecording: true }
sessionLocked: false
systemInput: true
```

The permissions were granted by the user through System Settings after the
helper was installed. (macOS required re-granting after the helper was
rebuilt/restarted.)

`cua.listApps()` returned the running applications (7 before starting the test
window, 9 with it).

## Functional check

A small local AppKit window (`examples/CuaTestWindow.swift`) was used so no
third-party app content was involved.

- Window title: `CUA macOS 13 Test Window`
- `getWindows` bounds: x=260 y=332 width=460 height=328; isOnScreen=true
- `getScreenshot`: 920×656 pixels (2× scale), output saved as
  `evidence/cua-test-window.webp`
- `getAccessibilityTree` contained `AXButton "增加计数"`
- `invoke(button)` → `dispatched: true`, the static text changed from
  `clicks: 0` to `clicks: 1`
- window-directed `click(button)` → `dispatched: true`, text changed to
  `clicks: 2`
- No new `dsh-cua-native-*.ips` crash reports appeared after installing the
  patched helper.

## Notes

- `getAccessibilityTree`/`screenshot` tests were performed on the author's
  machine, with the system permissions granted interactively. They do not
  exercise every CUA operation or every window type.
- The application-level access prompt shown by DSH is separate from the macOS
  Accessibility/Screen Recording permissions and was answered locally during
  the test.
