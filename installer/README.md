# TahoeGlass27 installer

A `.pkg` that installs `GGGlass` (macOS 27 shaders in `WindowServer`) and `ggapp` (in-app effects), keeps them active across restarts and logins without modifying the system volume, and adds the management app `TahoeGlass27.app`.

Only for macOS 26.7.1 (`25G241`), Intel (`x86_64`), SIP Filesystem Protections off, AMFI off (`amfi_get_out_of_my_way=0x1` or `1`). The package checks this itself and refuses other machines.

## Build

```bash
ggapp/build.sh && ggglass/build.sh && installer/build.sh
```
Produces `installer/build/TahoeGlass27.pkg` (and `installer/build/TahoeGlass27.app`, `installer/build/ggd`).

`GG_APP_RESOURCES=<folder>` overrides `ggapp/Resources/` (Settings preview assets extracted from macOS 27). Without them the package still builds and installs; only the System Settings slider preview lacks its images and localized strings.

Tests: `installer/tests/run.sh` (pure functions of `ggd` and the app, `ggd daemon --once` with fake commands, `check.sh`, `postinstall`, `uninstall.sh`; does not touch the real system).

## What is installed where

| Path | Contents |
|---|---|
| `/Library/TahoeGlass27/` | `GGGlass.dylib`, `gg27.metal`, optional `gg27.metallib`, `ggd` (root) |
| `/Library/TahoeGlass27/app/` | `GGAppLoader.dylib`, `GGApp.dylib`, `GGLegibility.dylib`, `Resources/` (root, not 777) |
| `/Users/Shared/TahoeGlass27/` | `disable` (kill-switch), `settings.plist` (`coordinatedGlass` enabled on fresh install) |
| `/Library/LaunchDaemons/com.tahoeglass27.daemon.plist` | `ggd daemon`: arms `GGGlass` for `WindowServer`, restarts `WindowServer` once at the login window, sets `DYLD_INSERT_LIBRARIES` for the user right at login |
| `/Library/LaunchAgents/com.tahoeglass27.agent.plist` | `ggd agent`: safety net, relaunches processes that have not loaded the loader |
| `/Applications/TahoeGlass27.app` | management app |

Logs: `/Library/Logs/TahoeGlass27/ggd.log` (daemon), `~/Library/Logs/TahoeGlass27/agent.log` (agent), `/Library/Logs/WindowServer/TahoeGlass27/ggglass.log` (`GGGlass`), `~/Library/Logs/TahoeGlass27/ggapp.log` (`ggapp`).

## Uninstall

Click **Uninstall…** in `TahoeGlass27.app`, or run:

```bash
sudo zsh "/Applications/TahoeGlass27.app/Contents/Resources/uninstall.sh"
```

`GGGlass` and the `ggapp` dylibs are kept until the next restart (the `com.tahoeglass27.cleanup` LaunchDaemon removes them once), so no environment variable ever points to a deleted file.

## Notes for developers

The dev setup (`ggapp install` + `ggapp session-on`, dylibs in `/Users/Shared/TahoeGlass27`) and the installed package use loaders at different paths: with both on, apps load `GGApp` twice. Before installing the package: `ggapp/ggapp session-off` (or `launchctl unsetenv DYLD_INSERT_LIBRARIES`).

## Updating after each change

```bash
ggapp/build.sh && ggglass/build.sh && installer/build.sh
```
Then open `installer/build/TahoeGlass27.pkg`. Updates do not need a restart: reopened apps get the new `ggapp`; a new `GGGlass` takes effect at the next restart. Only the first install needs a restart.
