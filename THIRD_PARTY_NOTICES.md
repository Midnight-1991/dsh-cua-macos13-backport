# Third-party notices

This repository is an unofficial community patch. It contains modified source
code derived from the projects below. All rights remain with their respective
copyright holders.

## DeepSeek Harness — `@deepseek-ai/dsh-cua-macos@0.3.0-rc.4`

- Source: <https://github.com/deepseek-ai/deepseek-harness> (`packages/computer-use/cua-macos`; npm package `@deepseek-ai/dsh-cua-macos@0.3.0-rc.4`)
- License: MIT
- Copyright (c) 2026 DeepSeek

The MIT license text for this project is reproduced at the top of the
repository `LICENSE` and again below.

```text
MIT License

Copyright (c) 2026 DeepSeek

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## Cua Driver

Parts of `Sources/CuaNative` are adapted from Cua Driver, as recorded in the
upstream package's `native/upstream.json`:

- Source: <https://github.com/trycua/cua>
- Tag: `cua-driver-rs-v0.28.0`
- Commit: `1b50c02e2d34734f64d2d22f54eb76cc97b4a663`
- License: MIT
- Copyright (c) 2025 Cua AI, Inc.
- Adapted files: `KeyboardInput.swift`, `WindowPointerInput.swift`,
  `PIDEventPoster.swift`, `ExactWindowFocus.swift`, `WindowSpaces.swift`,
  `AXAccess.swift`, `NativePlatform.swift`.

```text
MIT License

Copyright (c) 2025 Cua AI, Inc.

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

The DeepSeek Harness Computer Use icon (derived from Lucide, ISC) is not
redistributed in this repository.

## Notices about this patch

The modifications in `patches/cua-macos13.patch` are Copyright (c) 2026
Midnight-1991 and are provided under the MIT License (see `LICENSE`). They are
not an official DeepSeek or Cua release.
