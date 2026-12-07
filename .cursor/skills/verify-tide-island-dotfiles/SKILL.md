---
name: verify-tide-island-dotfiles
description: Verify Tide Island desktop overlays in hyprland-dotfiles, run the offscreen clipboard check, or measure the running shell's memory and CPU.
---

# Verify tide-island-dotfiles

The desktop service uses the symlinked tree at `~/.local/share/tide-island-dotfiles`. The repository source is `home/.local/share/tide-island-dotfiles`. Read the [feature map](features/README.md) before driving a journey.

## Launch

Use a disposable Hyprland desktop session or VM with Quickshell, the installed Tide Island backend and launcher, `cliphist`, `wl-clipboard`, and `grim`. Use a fresh session without another Tide or notification service on that display. Check `qs list --all` and `hyprctl monitors`. Keep the verifier, clipboard, and input on the disposable display.

From the dotfiles repository root, start a shell with private D-Bus and scratch directories.

```bash
export TIDE_ROOT="$PWD/home/.local/share/tide-island-dotfiles"
test -f "$TIDE_ROOT/shell.qml" && test -f "$TIDE_ROOT/qml/island/ClipboardLayer.qml"
export TIDE_EVIDENCE="$(mktemp -d /tmp/tide-island-proof.XXXXXX)"
export TIDE_SCRATCH="$(mktemp -d /tmp/tide-island-run.XXXXXX)"
printf 'Evidence directory %s\n' "$TIDE_EVIDENCE"
dbus-run-session -- bash --noprofile --norc -i
```

In that shell, set up cleanup and seed a minimal configuration. For the wallpaper journey, use the seeded paths below.

```bash
tide_cleanup() {
    if [[ -n ${tide_pid:-} ]]; then
        kill "$tide_pid" 2>/dev/null || true
        wait "$tide_pid" 2>/dev/null || true
    fi
    if [[ -n ${tide_awww_pid:-} ]]; then
        kill "$tide_awww_pid" 2>/dev/null || true
        wait "$tide_awww_pid" 2>/dev/null || true
    fi
    rm -rf -- "$TIDE_SCRATCH"
}
trap tide_cleanup EXIT
export HOME="$TIDE_SCRATCH/home"
export XDG_CONFIG_HOME="$HOME/.config" XDG_CACHE_HOME="$HOME/.cache"
export XDG_DATA_HOME="$HOME/.local/share" XDG_STATE_HOME="$HOME/.local/state"
export QT_QPA_PLATFORM=wayland
mkdir -p "$XDG_CONFIG_HOME/tide-island" "$HOME/wallpapers" "$XDG_DATA_HOME/applications"
python3 - <<'PY'
import json
import os
from pathlib import Path

home = Path.home()
config = Path(os.environ["XDG_CONFIG_HOME"]) / "tide-island/userconfig.json"
config.write_text(json.dumps({
    "wallpaperLibraryPath": str(home / "wallpapers"),
    "wallpaperPath": str(home / "selected-wallpaper.png"),
    "wallpaperCustomCommandEnabled": False,
    "wallpaperPywalEnabled": False,
}))
PY
TIDE_ISLAND_QML_PATH="$TIDE_ROOT" /usr/bin/tide-island --no-color >"$TIDE_EVIDENCE/shell.log" 2>&1 &
tide_pid=$!
```

Wait for `Configuration Loaded` in `shell.log`, then run Doctor. A healthy run also renders the island on the disposable monitor.

## Doctor

Run the read-only checks from the same shell. Match the config path and process ID in the instance list and require the journey's IPC methods. This instance has no app login.

```bash
printf 'Expected PID %s, config %s/shell.qml, display %s\n' "$tide_pid" "$TIDE_ROOT" "$WAYLAND_DISPLAY"
qs --version
hyprctl monitors
qs list -p "$TIDE_ROOT"
qs ipc --pid "$tide_pid" show
tail -35 "$TIDE_EVIDENCE/shell.log"
```

If the instance is absent, check the Quickshell log for the first import or compositor error. A Unix socket restriction blocks the full desktop path. Running `shell.qml` with Qt's offscreen platform also fails because `PanelWindow` requires a Wayland backend. Quickshell can emit a Qt version mismatch warning after a system Qt upgrade. Record the installed versions and treat a crash as a launch failure.

## Drive

Define the helpers in the disposable shell. Run the [feature recipe](features/README.md) for each requested entry point. Use `wtype` if available or type the listed keys in the disposable display.

```bash
tide_ipc() {
    printf 'IPC %s\n' "$*" | tee -a "$TIDE_EVIDENCE/actions.log"
    qs ipc --pid "$tide_pid" call "$@"
}
tide_capture() {
    timeout 5s grim "$TIDE_EVIDENCE/$1.png"
}
```

For a socket-restricted environment, run the clipboard component check from the dotfiles repository root.

```bash
.cursor/skills/verify-tide-island-dotfiles/run-clipboard
```

The helper hosts the production `ClipboardLayer.qml` in an offscreen Quickshell window. It seeds a disposable `cliphist` database. Qt Test types in the real search field, moves the selection, and presses Enter. A fixture `wl-copy` writes the decoded bytes to a file instead of requiring a compositor. Desktop IPC, layer-shell focus, and clipboard capture and ownership require the Wayland journey. The IPC bind warning for the offscreen fixture is expected in a socket-restricted shell.

## Evidence

Capture screenshots before and after an action, include the action text or command in `actions.log`, and verify any side effect independently. Use `wl-paste` for calculator clipboard transfer, the fixture marker for desktop launch, and `hyprctl` for workspace changes. For a journey with dependencies on apps or services, record a failure and the missing precondition if the required result stays unreachable.

Desktop logs and images go in the printed `/tmp/tide-island-proof.*` directory. The clipboard helper prints its own `/tmp/tide-clipboard-proof.*` directory containing screenshots, `actions.log`, the decoded fixture, and a checksum of the QML source. Capture clipboard data only from the disposable profile and use synthetic entries.

To measure the installed Tide service, run from the dotfiles repository root.

```bash
evidence=$(mktemp -d /tmp/tide-memory-proof.XXXXXX)
cgroup=$(systemctl --user show tide-island-dotfiles.service --property=ControlGroup --value)
test -n "$cgroup" &&
    .cursor/skills/verify-tide-island-dotfiles/sample-cgroup "/sys/fs/cgroup$cgroup" \
        --seconds 30 > "$evidence/tide-resources.csv"
printf '%s\n' "$evidence"
```

Use separate samples for a settled idle shell and repeated overview open and close. Keep the same displays, workspace contents, and playback state across comparisons. The sampler reports cgroup memory, including file cache and child processes, anonymous memory, and CPU as a percentage of one core.

## Cleanup

Exit the private shell to stop its recorded Tide process, remove the scratch files, and close its private D-Bus. Stop any feature-specific fixture processes using their recorded PIDs. The disposable compositor can then be closed. The offscreen helper cleans up its scratch directory on exit. Check the printed evidence directory after cleanup.

## Helpers

- `run-clipboard` launches the offscreen check and fails if search, keyboard selection, the decoded bytes, or the screenshots are wrong.
- `ClipboardProof.qml` hosts the clipboard overlay and drives its keyboard entry points.
- `sample-cgroup` reads the Tide service's cgroup v2 memory and CPU counters without interacting with the desktop.
