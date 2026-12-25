# Hyprland Dotfiles

My CachyOS/Arch desktop snapshot centered on Hyprland and a customized
Tide Island shell. The installer backs up conflicts, links the tracked files
into the target home, and keeps machine-specific display state out of Git.

## Included

- Hyprland configuration, adaptive workspace layout, animation presets, helpers, and seven coordinated themes
- Customized Tide Island QML, settings template, launcher, notification handling, and user service
- Dolphin (`Super+E`), Kitty, LazyVim, Btop, Fish, Fastfetch, and Anifetch with its GIF
- EasyEffects, pavucontrol, PipeWire overrides, GTK styling, fonts, and icons
- Helium as the default browser, Chromium as a fallback, and a safe extension restoration list
- Bluetui and NetworkManager's `nmtui`, including desktop launchers
- rishot for animated Wayland screenshots and annotation (`Super+Shift+S`)
- The complete wallpaper library through Git LFS

Browser profiles, cookies, passwords, histories, paired Bluetooth device IDs,
caches, host identity, GPU drivers, kernels, gaming applications, Discord,
Spotify, OBS, VSCodium, and inactive Waybar/SwayNC backups are intentionally
excluded.

## Fresh CachyOS install

Install the tools needed to clone this public LFS repository:

```bash
sudo pacman -S --needed git git-lfs base-devel
git lfs install
git clone https://github.com/Maus21/hyprland-dotfiles.git
cd hyprland-dotfiles
git lfs pull
./install.sh --dry-run
./install.sh
```

The normal install may ask for sudo while installing repository/AUR packages.
Existing unmanaged files are moved under
`~/.dotfiles-backups/YYYYMMDD-HHMMSS/`; nothing is silently overwritten.
For a fresh rishot installation, the installer clones a pinned upstream revision
into `~/.local/share/rishot` and applies the Hyprland cursor fix. It preserves
existing rishot checkouts, links the launcher and desktop metadata, and verifies
the commands required by Tide Island and the `Super+Shift+S` screenshot workflow.

Start Hyprland once, then generate the local display profile:

```bash
./scripts/configure-displays
```

The generator prefers an external display as primary, assigns workspaces 1–5
to it and 6–10 to a second display, or assigns all ten to the only display.
It also marks that output as XWayland primary so Wine/Proton games inherit the
same display choice.
Its `~/.config/hypr/hardware.lua` output is intentionally ignored by Git.

Useful installer options:

```text
--dry-run        Show package, backup, link, and service operations
--skip-packages  Only restore configuration and assets
--skip-services  Do not enable the Tide Island user service
--skip-rishot    Do not clone or link the user-local rishot installation
```

Set `DOTFILES_TARGET_HOME` to exercise the installer against a temporary home.
The installer is idempotent: matching links and service files are skipped, and
locally managed Tide preferences are preserved on later runs.

## Browser restore

Helium and Chromium are installed, with Helium configured as the default and
used by Tide Island's DuckDuckGo search. Personal browser databases are not
copied. Sign in or configure the browser normally, then use
`packages/browser-extensions.tsv` as the extension checklist. Each ID can be
opened as:

```text
https://chromewebstore.google.com/detail/EXTENSION_ID
```

## Maintenance

- Edit linked configs normally; tracked file changes appear in this clone.
- Tide's mutable `userconfig.json` and generated monitor profile stay local.
  Promote intentional Tide changes back into `templates/tide-userconfig.json`
  after replacing absolute home paths with `__HOME__`.
- Run `./scripts/secret-scan` before every push.
- Review `versions.lock` when Hyprland or Tide Island upgrades change their APIs.
- Run `git lfs status` before pushing new wallpapers or binary assets.

The current Fish configuration keeps optional Spicetify and OpenCode paths but
does not install those applications. To switch the login shell after install:

```bash
chsh -s /usr/bin/fish
```

## Tide Island 1.0.41 Wi-Fi backend

Tide Island 1.0.41-1 marks its Wi-Fi and Bluetooth pairing singletons as
uncreatable, leaving both unavailable in QML. Build the patched backend from
the cached AUR source archive with:

```bash
./scripts/build-tide-island-backend.sh
sudo ./scripts/enable-internal-wifi.sh
systemctl --user daemon-reload
systemctl --user restart tide-island-dotfiles.service
```

The user service loads this local backend only while `tide-island 1.0.41-1` is
installed. After a package upgrade, it uses the packaged backend again. The
internal RTL8822CE adapter is currently blacklisted by
`/etc/modprobe.d/disable-internal-wifi.conf`; the enable script moves that
file to a `.disabled` backup and loads the driver.
