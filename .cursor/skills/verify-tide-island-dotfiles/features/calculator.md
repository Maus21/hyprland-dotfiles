# Calculator

Type a calculation in the island and copy the answer from the keyboard.

## Sub-features

- `calculator-evaluate` displays the evaluated expression.
- `calculator-copy` puts the displayed result on the clipboard.
- `calculator-dismiss` closes the overlay.

## How to get to it (user POV)

- Use Super+T in a Hyprland setup with the Tide calculator binding.
- From a terminal, call the Tide IPC action `tide toggleCalculator`.

## Driving it with Quickshell IPC and keyboard

- Require a healthy Tide instance, `/usr/bin/qalc`, `wl-copy`, and `wl-paste`.
- Run `tide_ipc tide toggleCalculator`. Confirm the `Calculator` heading and `Type an expression...` before `tide_capture calculator-open`.
- Type `2+2` in the focused field. With `wtype`, run `wtype '2+2'`. Wait until `4` appears, record the input in `actions.log`, and run `tide_capture calculator-result`.
- Press Enter with `wtype -k Return` or the keyboard. Run `wl-paste --no-newline | tee "$TIDE_EVIDENCE/calculator-clipboard.txt"` and require exactly `4`. Capture the closed overlay with `tide_capture calculator-copied`.
- Reopen. The field should show its placeholder. Press Escape with `wtype -k Escape` or the keyboard and run `tide_capture calculator-dismissed`. Separately reopen and call `tide_ipc tide toggleCalculator` again to exercise closing from the same IPC action.

## Gotchas

- The result arrives after a debounce and subprocess execution. Wait until it is visible before pressing Enter.
- Capture and test the clipboard on the disposable display.
