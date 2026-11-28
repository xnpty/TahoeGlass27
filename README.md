# TahoeGlass27

Backports the Liquid Glass of macOS 27 to **macOS 26.7.1 Tahoe (build `25G241`)** on Intel `x86_64` Macs, including Hackintosh systems running **NullMoth NVIDIA GPUs (`NVMTLDriver`)**.

> [!NOTE]
> Based on and ported from [trungkiengrxer/GoldenGateGlassBackport](https://github.com/trungkiengrxer/GoldenGateGlassBackport) (originally targeting macOS 26.6 build `25G72`), adapted for macOS 26.7.1 (`25G241`) with late-loaded `MTLLibrary` driver support for NullMoth (`NVMTLDriver`), live Light/Dark Dock appearance tracking, and direct System Settings slider synchronization.

## Read this first

- **Risky by design.** This project runs unsigned code inside `WindowServer` and inside your apps on a system with SIP and AMFI disabled. A bug can crash `WindowServer`, log you out, or leave you unable to log in. Use it only on a machine you can recover and keep a backup.
- **One exact system only:** macOS **26.7.1** build **`25G241`**, Intel (`x86_64`), System Integrity Protection with **Filesystem Protections disabled**, and AMFI disabled (`amfi_get_out_of_my_way=1` or `0x1` in `boot-args`). The patches rely on private symbols and memory layouts specific to build `25G241`; the installer and app check every requirement and refuse to run otherwise. Apple Silicon and other builds are not supported.
- **Unsigned package.** `TahoeGlass27.pkg` is not signed or notarized, so macOS blocks it on first open (see [Install](#install)).
- **Emergency off switch:** create `/Users/Shared/TahoeGlass27/disable` and restart; `WindowServer` then starts without `GGGlass`. If you cannot log in, create that file from Recovery (on the Data volume) or over SSH. `GGGlass` also creates it automatically if `WindowServer` crashes repeatedly right after loading, and `ggapp` excludes any app that crashes 3 times in a row.
- **Not from Apple.** This is an independent open-source project, not affiliated with, endorsed by, or supported by Apple Inc.

## What's new in TahoeGlass27

- **macOS 26.7.1 (`25G241`) port:** updated SkyLight MIG 30591 (`PostCoordinatedDistributedNotificationFenced`) offsets and byte verification tables for `25G241`, verified SwiftUI `SidebarRow_Mac` and DesignLibrary hooks on `25G241`.
- **NullMoth NVIDIA (`NVMTLDriver`) support:** watches late-loaded Metal driver bundles via `_dyld_register_func_for_add_image` and swizzles `MTLLibrary` protocol conformers dynamically when `GPUBundles` / `NVMTLDriver` loads after `GGGlass` initializes.
- **Out-of-the-box Liquid Glass slider:** fresh installs enable `coordinatedGlass` automatically, and committing the System Settings > Appearance Liquid Glass slider updates both apps (type 12 coordinated notification) and `WindowServer` (`settings.plist` + `com.tahoeglass27.glass.tint`).
- **Light / Dark mode tracking fix:** `WindowServer` recognizes both macOS 26 and macOS 27 Dock recipes when switching Light ↔ Dark mode, and `GGLegibility` recommits app glass layers on `AppleInterfaceThemeChangedNotification`.
- **Optional `MetalToolchain` build:** builds cleanly even without Xcode's optional `MetalToolchain` component (compiling `gg27.metal` at runtime in ~1.5 s, or using precompiled `gg27.metallib` when built with `MetalToolchain`).

## Features

### Glass rendering in WindowServer (`GGGlass`)

Replaces QuartzCore 26.7.1 glass shaders inside `WindowServer` with a port of the macOS 27 glass algorithm (refraction, blur, highlights, shadows, light/dark and active/inactive variants) and drops the legacy 26.x key-window white edge highlight.

### In-app behavior (`ggapp`)

| Feature | What changes |
|---|---|
| Interactive glass buttons | Glass buttons flex and glow when pressed, including SwiftUI `.glass` button styles |
| Window controls | macOS 27 close, minimize and zoom buttons |
| Toolbar button press | Toolbar buttons get the macOS 27 glass press highlight |
| Scroll edge effect | macOS 27 scroll pocket under toolbars and titlebars (`ThinFilm`, `Conditional`, `Hard`) |
| Sidebar | Non-floating sidebars, macOS 27 icon and text colors, semibold selected row, glass search field, Catalyst sidebars |
| Interactive menus | Glass highlight follows the pointer in menus |
| Window corners | macOS 27 window corner radius |
| Glass transparency slider | macOS 27 Liquid Glass slider (`0.0` crystal clear → `1.0` tinted) in System Settings > Appearance with preview; apps, Dock, Control Center, Notification Center and Spotlight follow it |
| Per-glass recipes | Regular, clear, sidebar, menu, Dock, Control Center, widgets and notifications use macOS 27 recipes |

### Management app (`TahoeGlass27.app`)

Installed in `/Applications/TahoeGlass27.app`: shows machine requirements, background helper status, `WindowServer` shader status, per-effect switches, crash-excluded apps ("Allow Again"), logs shortcut, master off/on toggle, and uninstaller.

## Install

Download `TahoeGlass27.pkg` from [Releases](https://github.com/xnpty/TahoeGlass27/releases), or [build it from source](#build-from-source). Because it is unsigned, right-click the package and choose **Open**, or remove the quarantine attribute first:

```bash
xattr -d com.apple.quarantine TahoeGlass27.pkg
```

Restart after the first install. Updates install over the old version without a restart: reopen apps to use the new in-app effects; `WindowServer` changes take effect at the next restart.

> [!IMPORTANT]
> If you previously installed `Golden Gate Glass` (`/Library/GoldenGate`), uninstall it and restart **before** installing `TahoeGlass27.pkg` so two copies do not hook `WindowServer` or `DYLD_INSERT_LIBRARIES` simultaneously.

Everything installs outside the sealed system volume (`/Library/TahoeGlass27`, LaunchDaemon/LaunchAgent `com.tahoeglass27.*`, `/Applications/TahoeGlass27.app`). See [installer/README.md](installer/README.md) for the exact file layout and log paths.

## Use

- **Glass transparency (clear → tinted):** System Settings > Appearance > **Liquid Glass** slider (`0.0` = maximum transparency, `0.5` = default, `1.0` = opaque), or via CLI:
  ```bash
  ggglass/ggglass tint 0.0
  ```
- **Effects:** open `TahoeGlass27` in Applications and toggle individual effects (applies to apps opened afterwards).
- **Turn off app effects:** "Turn Everything Off" in `TahoeGlass27.app`, or `defaults write -g GGApp.disable -bool true`, then reopen apps.
- **Turn off WindowServer glass:** create `/Users/Shared/TahoeGlass27/disable` and restart.
- **Uninstall:** click **Uninstall…** in `TahoeGlass27.app`, or run:
  ```bash
  sudo zsh "/Applications/TahoeGlass27.app/Contents/Resources/uninstall.sh"
  ```
  Then restart; remaining dylibs are cleaned up automatically at boot by `com.tahoeglass27.cleanup`.

## Known limitations

- Scroll edge effect covers the top edge only; table headers are not forced to the Hard style yet, and its opacity does not follow the transparency slider yet.
- Widgets keep the 26.x tint matrix; text buttons in notifications ("Clear", "Show Less") are not glass yet.
- Surfaces introduced only in macOS 27 (glass alerts/sheets, Campo background) and `liquidLens` controls (switch, slider, segmented lens) are not recreated.

## Build from source

Requires Xcode 26 (`swiftc`, `clang`, `actool`; optionally install `xcodebuild -downloadComponent MetalToolchain` to precompile `gg27.metallib`).

```bash
ggapp/build.sh && ggglass/build.sh && GG_VERSION=0.1.0 installer/build.sh
```

The installer package is written to `installer/build/TahoeGlass27.pkg`.

## Tests

```bash
installer/tests/run.sh
ggapp/tests/cli.sh
ggglass/tests/cli.sh
ggapp/tests/abi.sh
ggapp/tests/run-tests.sh
ggglass/tests/run-tests.sh
```

The installer and CLI tests use fake `launchctl` binaries and temporary folders and do not touch the running system. `ggapp/tests/abi.sh`, `ggapp/tests/run-tests.sh`, and `ggglass/tests/run-tests.sh` target a real macOS 26.7.1 (`25G241`) machine.

## Layout

| Folder | Contents |
|---|---|
| `ggapp/` | In-app effects (`GGAppLoader.dylib`, `GGApp.dylib`, `GGLegibility.dylib`), dev CLI `ggapp`, tests |
| `ggglass/` | `GGGlass.dylib` for `WindowServer`, `ggtint` / `ggglass` CLI, tests |
| `installer/` | `ggd` helper (`com.tahoeglass27.daemon` / `com.tahoeglass27.agent`), `TahoeGlass27.app`, `.pkg` scripts, uninstaller, tests |
| `glass-harness/` | macOS 27 glass shader port (`shaders/glass26_replica.metal`) and offline GPU comparison tools |
| `abi/` | Baseline glass ABI reference from build `25G72` used by the harness |
| `measurements/` | Baseline glass states measured on `25G72` |

## Credits

- Upstream project & reverse engineering: [trungkiengrxer/GoldenGateGlassBackport](https://github.com/trungkiengrxer/GoldenGateGlassBackport).
- macOS 26.7.1 (`25G241`) port, NullMoth `NVMTLDriver` late-load Metal swizzling, Light/Dark Dock tracking, and `TahoeGlass27` packaging: [xnpty/TahoeGlass27](https://github.com/xnpty/TahoeGlass27).

## Apple assets

No Apple binaries are included. The System Settings slider preview uses images and a string table from macOS 27 (`ggapp/Resources/SettingsPreview/`, see [ggapp/README.md](ggapp/README.md)), and the app icon uses the macOS 26 Tahoe wallpaper. They remain the property of Apple Inc. macOS, Liquid Glass, and related names are trademarks of Apple Inc.
