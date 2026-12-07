#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
test_home="$(mktemp -d)"
trap 'rm -rf -- "$test_home"' EXIT

mkdir -p "$test_home/.config/kitty"
printf 'unmanaged\n' >"$test_home/.config/kitty/kitty.conf"

DOTFILES_TARGET_HOME="$test_home" "$repo_root/install.sh" --skip-packages --skip-services --skip-rishot >/dev/null
backup_count="$(find "$test_home/.dotfiles-backups" -type f | wc -l)"
test "$backup_count" -eq 1
DOTFILES_TARGET_HOME="$test_home" "$repo_root/install.sh" --skip-packages --skip-services --skip-rishot >/dev/null
test "$(find "$test_home/.dotfiles-backups" -type f | wc -l)" -eq "$backup_count"

test -L "$test_home/.config/hypr/hyprland.lua"
test -L "$test_home/.config/hypr/themes/noir.theme"
test -L "$test_home/.config/kitty/kitty.conf"
rg -qx 'confirm_os_window_close -1' "$test_home/.config/kitty/kitty.conf"
rg -qF 'kitty @ load-config --override confirm_os_window_close=0' "$test_home/.config/fish/config.fish"
rg -qF 'kitty @ load-config --ignore-overrides' "$test_home/.config/fish/config.fish"
test -L "$test_home/.config/fish/config.fish"
test -L "$test_home/.local/share/anifetch-cat.gif"
test -L "$test_home/Pictures/wallpapers/jpn.jpg"
test -x "$test_home/.local/bin/tide-launch-desktop"
rg -qF 'prefers_non_default_gpu="$(entry_value PrefersNonDefaultGPU' "$test_home/.local/bin/tide-launch-desktop"
rg -qF 'launch_prefix=(prime-run)' "$test_home/.local/bin/tide-launch-desktop"
"$repo_root/tests/tide-launch-desktop.sh" "$test_home/.local/bin/tide-launch-desktop"
test -x "$test_home/.local/bin/start-tide-island"
test -x "$test_home/.local/bin/tide-island-dotfiles-backend"
bash -n "$test_home/.local/bin/tide-island-dotfiles-backend"
bash -n "$test_home/.local/bin/start-tide-island"
rg -qF 'systemctl --user import-environment HYPRLAND_INSTANCE_SIGNATURE WAYLAND_DISPLAY' \
  "$test_home/.local/bin/start-tide-island"
rg -qF 'service_signature' "$test_home/.local/bin/start-tide-island"
rg -qF 'systemctl --user restart tide-island-dotfiles.service' \
  "$test_home/.local/bin/start-tide-island"
rg -qF 'say_run systemctl --user import-environment HYPRLAND_INSTANCE_SIGNATURE WAYLAND_DISPLAY' \
  "$repo_root/install.sh"
rg -qF 'say_run systemctl --user restart tide-island-dotfiles.service' \
  "$repo_root/install.sh"
test -L "$test_home/.local/share/applications/bluetui.desktop"
test -L "$test_home/.local/share/applications/nmtui.desktop"
test -f "$test_home/.config/tide-island/userconfig.json"
test -f "$test_home/.config/systemd/user/tide-island-dotfiles.service"
rg -qF 'ExecStart=%h/.local/bin/tide-island-dotfiles-backend' \
  "$test_home/.config/systemd/user/tide-island-dotfiles.service"
rg -qF "$test_home/Pictures/wallpapers" "$test_home/.config/tide-island/userconfig.json"
! rg -q '/home/' "$test_home/.config/tide-island/userconfig.json"
rg -qF '"wallpaperCustomCommandEnabled": false' "$test_home/.config/tide-island/userconfig.json"
rg -qF '"wallpaperPath": ""' "$test_home/.config/tide-island/userconfig.json"
rg -qF 'readonly property string wallpaperStatePath:' \
  "$test_home/.local/share/tide-island-dotfiles/qml/island/WallpaperPickerLayer.qml"
rg -qF "with open(state_path,'w',encoding='utf-8')" \
  "$test_home/.local/share/tide-island-dotfiles/qml/island/WallpaperPickerLayer.qml"
rg -qF 'function setWallpaper(wallpaperPath)' \
  "$test_home/.local/share/tide-island-dotfiles/shell.qml"
rg -qF 'call overview setWallpaper "$WALLPAPER"' \
  "$test_home/.local/bin/hypr-theme-switcher"
rg -qx 'helium-browser-bin' "$repo_root/packages/pacman.txt"
rg -qx 'grim' "$repo_root/packages/pacman.txt"
! rg -qx 'hyprshot' "$repo_root/packages/pacman.txt"
! rg -qx 'satty' "$repo_root/packages/pacman.txt"
! rg -qx 'slurp' "$repo_root/packages/pacman.txt"
rg -qx 'libqalculate' "$repo_root/packages/pacman.txt"
rg -qx 'imagemagick' "$repo_root/packages/pacman.txt"
rg -qx 'quickshell' "$repo_root/packages/pacman.txt"
rg -qx 'xorg-xrandr' "$repo_root/packages/pacman.txt"
rg -qx 'tide-island' "$repo_root/packages/aur.txt"
rg -q '^nngceckbapebfimnlniiiahkandclblb' "$repo_root/packages/browser-extensions.tsv"
rg -q 'duckduckgo.com' "$repo_root/home/.local/share/tide-island-dotfiles/qml/island/WebSearchLayer.qml"
! rg -n -i '\brofi\b' \
  "$repo_root/home/.config/hypr" \
  "$repo_root/home/.local/bin" \
  "$repo_root/home/.local/share/tide-island-dotfiles" \
  "$repo_root/packages" \
  "$repo_root/README.md"

dry_home="$(mktemp -d)"
DOTFILES_TARGET_HOME="$dry_home" "$repo_root/install.sh" --dry-run --skip-packages --skip-services >/dev/null
test -z "$(find "$dry_home" -mindepth 1 -print -quit)"
rmdir "$dry_home"

fake_bin="$test_home/fake-bin"
mkdir -p "$fake_bin"
cat >"$fake_bin/pacman" <<'EOF'
#!/usr/bin/env bash
if [ "${1:-}" = "-Q" ] && [ "${2:-}" = "pipewire-alsa" ]; then
  exit 0
fi
exit 1
EOF
chmod +x "$fake_bin/pacman"
package_dry_home="$(mktemp -d)"
package_dry_output="$(PATH="$fake_bin:$PATH" DOTFILES_TARGET_HOME="$package_dry_home" \
  "$repo_root/install.sh" --dry-run --skip-services)"
rg -q 'git clone --depth 1 --revision=[0-9a-f]{40} https://github.com/Gakuseei/rishot.git' <<<"$package_dry_output"
rg -q 'git -C .* apply .*patches/rishot-hyprland-screenshot-cursor\.patch' <<<"$package_dry_output"
rg -q '^\+ yay .*tide-island' <<<"$package_dry_output"
! rg -q '^\+ yay .*pipewire-alsa' <<<"$package_dry_output"
! rg -q '^\+ yay .*github-cli.*tide-island' <<<"$package_dry_output"
rg -q '^\+ yay .*github-cli[[:space:]]*$' <<<"$package_dry_output"
test -z "$(find "$package_dry_home" -mindepth 1 -print -quit)"
rmdir "$package_dry_home"

printf 'Smoke test passed for %s\n' "$test_home"
