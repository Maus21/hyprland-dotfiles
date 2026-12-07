# Wallpaper picker

Browse and filter a wallpaper library and apply a selected image to the desktop.

## Sub-features

- `wallpaper-list` shows seeded wallpapers and renders thumbnails.
- `wallpaper-search` filters by filename.
- `wallpaper-apply` changes the desktop and copies the selection to the configured target.

## How to get to it (user POV)

- Use Super+Page Down in a Hyprland setup with the Tide wallpaper binding.
- Call `tide toggleWallpaperPicker` from a terminal.

## Driving it with Quickshell IPC and keyboard

- Seed the private library from Launch. Start the wallpaper daemon in the disposable session if it is absent, save its PID, and capture its log.

  ```bash
  magick -size 640x360 xc:royalblue "$HOME/wallpapers/Tide Blue.png"
  magick -size 640x360 xc:seagreen "$HOME/wallpapers/Tide Green.png"
  if ! awww query; then
      awww-daemon >"$TIDE_EVIDENCE/awww.log" 2>&1 &
      tide_awww_pid=$!
  fi
  awww query
  ```

- Run `tide_ipc tide toggleWallpaperPicker`. Confirm both seeded thumbnails are present. Type `Tide Green` in `Search wallpapers by name...` and confirm only the green image remains. Record the query and capture `wallpaper-filtered`.
- Press Enter to apply the visible result. Capture the changed background and require both `awww query` and `cmp "$HOME/wallpapers/Tide Green.png" "$HOME/selected-wallpaper.png"` to confirm the applied file. Reopen and click the blue card to center it if needed, then click the centered card to apply it. Verify the blue target the same way.
- Reopen and press Escape. Confirm the picker closes without changing the target file. The Launch cleanup will stop the daemon if this run started it.

## Gotchas

- Apply requires `awww`, a reachable daemon on the verification display, and a writable configured target. A picker close by itself does not prove apply succeeded.
- The software must be able to decode the fixture images before a missing thumbnail counts as a rendering problem.
