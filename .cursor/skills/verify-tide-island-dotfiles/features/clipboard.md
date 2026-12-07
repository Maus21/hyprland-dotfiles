# Clipboard

Search recent clipboard history and put an older text or image entry back on the clipboard.

## Sub-features

- `clipboard-capture` stores text and image selections using the running clipboard watchers.
- `clipboard-search` filters item previews and shows an empty result for a missing match.
- `clipboard-copy` restores an entry and dismisses the overlay.
- `clipboard-remove` removes one entry with its × button or Shift+Delete.
- `clipboard-remove-all` clears the full history after confirmation.
- `clipboard-scroll` shows a side pill when history exceeds the list height.
- `clipboard-dismiss` closes the overlay without changing the selection.

## How to get to it (user POV)

- Press Super+H in the installed Hyprland dotfiles.
- Call `tide toggleClipboard` on the Tide Island instance from a terminal.

## Driving it with Quickshell IPC and keyboard

- In the disposable session, copy `Tide proof alpha` and `Tide proof beta` with `printf %s 'Tide proof alpha' | wl-copy` and `printf %s 'Tide proof beta' | wl-copy`. After each copy require that `cliphist list` from that session contains the corresponding fixture before continuing.
- Run `tide_ipc tide toggleClipboard`. Confirm the `Clipboard` heading and both fixture rows. Capture `clipboard-history` and record the action. In a session with the dotfiles installed, repeat via Super+H.
- Add enough distinct fixtures to overflow the list. Scroll down and confirm the right-side pill moves. Drag the pill back up and confirm the first row returns.
- Type `zz-tide-missing-zz` and confirm `No matches`. Replace the query with `Tide proof`, select alpha using the arrow keys, and capture the selection. Press Enter. Require `wl-paste --no-newline` to return `Tide proof alpha` and confirm the overlay closes. Reopen and click the beta row. Check the clipboard the same way.
- Copy a synthetic PNG with `wl-copy --type image/png < "$HOME/wallpapers/Tide Blue.png"` after creating the fixture per [Wallpaper picker](wallpaper-picker.md). Wait for the image row, copy a different text item, then select the image from history. Compare `wl-paste --type image/png --no-newline` against the original PNG with `cmp`.
- Search for the disposable text fixtures. Click × on one row and press Shift+Delete on the other. Confirm the filter shows `No matches`, both entries are absent from the disposable `cliphist list`, and the current selection still pastes the same bytes.
- With a filter that hides some fixtures, choose **Remove all**. Confirm **Cancel** leaves the list intact. Choose **Remove all** again and confirm. Require `Clipboard history is empty`, an empty history database, and the same bytes from `wl-paste --no-newline` as before the clear.
- Reopen and press Escape. Confirm the overlay closes and the last selection remains on the clipboard. Repeat opening and closing with the same IPC action or installed shortcut.
- In a socket-restricted sandbox, run `.cursor/skills/verify-tide-island-dotfiles/run-clipboard`. Inspect the reported evidence directory after the script exits.

## Gotchas

- Keep the clipboard database and display private. Clipboard history can contain real user data.
- Search matches the preview returned by `cliphist`. An image appears as a binary entry with its type and dimensions.
- If a copied fixture never appears, check the watcher and Wayland data-control support and report the capture journey as a failure.
