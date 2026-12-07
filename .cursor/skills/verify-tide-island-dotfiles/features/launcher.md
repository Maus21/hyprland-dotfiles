# App launcher

Find an installed application by name or desktop-entry metadata and launch the selected result.

## Sub-features

- `launcher-scan` discovers desktop entries.
- `launcher-filter` matches search text and displays no rows for an absent entry.
- `launcher-start` executes the selected fixture.

## How to get to it (user POV)

- Use Super+R in a Hyprland setup with the Tide launcher binding.
- Call `tide toggleLauncher` from a terminal.

## Driving it with Quickshell IPC and keyboard

- Before the first open, write a disposable desktop entry. The production scanner looks under the private home created by Launch.

  ```bash
  cat > "$XDG_DATA_HOME/applications/tide-proof.desktop" <<EOF
  [Desktop Entry]
  Type=Application
  Name=Tide Proof App
  Comment=Launcher verification fixture
  Exec=/usr/bin/touch $TIDE_EVIDENCE/launcher-started
  Terminal=false
  EOF
  ```

- Run `tide_ipc tide toggleLauncher` and wait for the application list. Type `zz-tide-no-match-zz`, confirm `No matches`, then capture `launcher-no-match`.
- Replace the query with `Tide Proof App`. Confirm the unique row is selected and capture `launcher-result`.
- Press Enter on the selected row. On a separate open, repeat by clicking the row. For each entry, capture the closed overlay and check `stat "$TIDE_EVIDENCE/launcher-started"` to verify the fixture executed. Clear the marker between the keyboard and mouse runs.
- Open again, press Escape and capture the resting island. Use the same IPC action twice to exercise the open and close toggle.

## Gotchas

- The launcher calls `/home/lorenzo/.local/bin/tide-launch-desktop`, which starts a user systemd scope. If the private session cannot reach that manager or the desktop entry is not visible to the scope, report the absent marker as a launch failure even when discovery works.
- The overlay can close when the helper exits. Only the marker confirms launch.
