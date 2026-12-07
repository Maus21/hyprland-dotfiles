# Workspace overview

Open a visual overview of the Hyprland workspaces and use it to switch to another workspace.

## Sub-features

- `overview-open` shows populated workspace cards.
- `overview-switch` selects a workspace and updates the compositor's active workspace.
- `overview-move-window` drags a window to a different workspace and shows its preview in the destination card.
- `overview-close` dismisses the overview without switching.

## How to get to it (user POV)

- Use Super+Tab in the Hyprland bindings that call `overview toggle`.
- Call `overview open`, `overview toggle`, or `overview close` from a terminal.
- A configured island click action can also dispatch `toggleOverview`.

## Driving it with Quickshell IPC and Hyprland

- Create a distinct window on each of workspaces 1 and 2 via your disposable desktop's normal workspace and application shortcuts. Start on workspace 1. Write `hyprctl -j clients` and `hyprctl -j activeworkspace` to the evidence directory as the initial state.
- Run `tide_ipc overview open` and `tide_capture overview-open` once both workspace cards are visible. Click an empty part of the workspace 2 card. Run `hyprctl -j activeworkspace | tee "$TIDE_EVIDENCE/overview-active-after.json"` and require workspace 2. Capture the resting island and the newly active workspace.
- Reopen the overview and drag the window from workspace 1 into workspace 2 with the configured window-drag button. Capture the drop and use `hyprctl -j clients` to verify the window's workspace. Confirm its preview appears once in the destination card. Close and reopen to confirm all cards use the current wallpaper and previews appear in their assigned cards.
- Open using `tide_ipc overview toggle`, then close using `tide_ipc overview close`. Verify the workspace stays 2. For the configured island click action, choose the configured button on the resting capsule and capture the opened overview, then dismiss it.

## Gotchas

- The startup data is asynchronous. Allow both cards to populate. If the fixture windows or cards are missing, record the compositor listing and fail the switch journey.
- The overview handlers return early on Niri. This recipe needs Hyprland.
