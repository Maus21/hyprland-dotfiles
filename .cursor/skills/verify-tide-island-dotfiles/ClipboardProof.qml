import QtQuick
import QtTest
import Quickshell

Scope {
    id: proof
    property int step: 0
    property bool closed: false
    readonly property string evidence: Quickshell.env("TIDE_PROOF_EVIDENCE")
    readonly property bool removeAll: Quickshell.env("TIDE_PROOF_ACTION") === "remove-all"

    function displaysText(item, text) {
        return findItem(item, child => child.visible && child.text === text) !== null;
    }

    function findItem(item, matches) {
        if (matches(item))
            return item;
        for (const child of item.children) {
            const found = findItem(child, matches);
            if (found)
                return found;
        }
        return null;
    }

    function capture(name) {
        images.grabImage(window.contentItem).save(evidence + "/" + name + ".png");
    }

    function typeText(text) {
        for (const character of text)
            input.keyClickChar(character, Qt.NoModifier, -1);
    }

    function click(item) {
        input.mouseClick(item, item.width / 2, item.height / 2, Qt.LeftButton, Qt.NoModifier, -1);
    }

    Window {
        id: window
        visible: true
        width: 680
        height: 380

        ClipboardLayer {
            onCloseRequested: {
                window.visible = false;
                proof.closed = true;
            }
        }

        TestEvent { id: input }
        TestResult { id: images }
    }

    Timer {
        interval: 50
        repeat: true
        running: !proof.removeAll
        onTriggered: {
            const content = window.contentItem;
            const history = proof.findItem(content, item => item.objectName === "clipboardHistory");
            const pill = proof.findItem(content, item => item.objectName === "clipboardScrollPill");
            switch (proof.step) {
            case 0:
                if (!window.active || !pill || !pill.visible || !proof.displaysText(content, "two latest"))
                    return;
                proof.capture("clipboard-history");
                console.log("Scroll down in the history list.");
                input.mouseWheel(history, history.width / 2, history.height / 2, Qt.NoButton, Qt.NoModifier, 0, -360, -1);
                break;
            case 1: {
                if (pill.position <= 0)
                    return;
                proof.capture("clipboard-scrolled");
                console.log("Drag the side pill back to the top.");
                const thumb = pill.contentItem;
                input.mousePress(thumb, thumb.width / 2, thumb.height / 2, Qt.LeftButton, Qt.NoModifier, -1);
                input.mouseMove(pill, pill.width / 2, 1, -1, Qt.LeftButton, Qt.NoModifier);
                input.mouseRelease(pill, pill.width / 2, 1, Qt.LeftButton, Qt.NoModifier, -1);
                break;
            }
            case 2:
                if (pill.position > 0.01 || !proof.displaysText(content, "remove fixture mouse"))
                    return;
                console.log("Search for the two removal fixtures.");
                proof.typeText("remove fixture");
                break;
            case 3: {
                const remove = proof.findItem(content, item => item.objectName === "removeClipboardEntry"
                    && item.parent.modelData.preview === "remove fixture mouse");
                if (!remove || !remove.visible || pill.visible)
                    return;
                console.log("Click the remove button on the mouse fixture.");
                proof.click(remove);
                break;
            }
            case 4:
                if (proof.displaysText(content, "remove fixture mouse")
                        || !proof.displaysText(content, "remove fixture keyboard"))
                    return;
                console.log("Press Shift+Delete on the remaining fixture.");
                input.keyClick(Qt.Key_Delete, Qt.ShiftModifier, -1);
                break;
            case 5:
                if (!proof.displaysText(content, "No matches") || pill.visible)
                    return;
                proof.capture("clipboard-no-match");
                console.log("Replace the query with two.");
                input.keyClick(Qt.Key_A, Qt.ControlModifier, -1);
                proof.typeText("two");
                break;
            case 6:
                if (!proof.displaysText(content, "two <b>kept</b>")
                        || proof.displaysText(content, "one unrelated"))
                    return;
                console.log("Move to the second result with Down.");
                input.keyClick(Qt.Key_Down, Qt.NoModifier, -1);
                break;
            case 7:
                proof.capture("clipboard-selected");
                console.log("Press Enter to copy the selected result.");
                input.keyClick(Qt.Key_Return, Qt.NoModifier, -1);
                break;
            case 8:
                if (!proof.closed)
                    return;
                console.log("PASS: Clipboard closed after copying the filtered entry.");
                Qt.quit();
                break;
            }
            proof.step++;
        }
    }

    Timer {
        interval: 50
        repeat: true
        running: proof.removeAll
        onTriggered: {
            const content = window.contentItem;
            const removeAll = proof.findItem(content, item => item.objectName === "removeAllClipboardEntries");
            const cancel = proof.findItem(content, item => item.objectName === "cancelClipboardRemoval");
            switch (proof.step) {
            case 0:
                if (!window.active || !removeAll || !removeAll.enabled)
                    return;
                proof.typeText("two");
                break;
            case 1:
                if (!proof.displaysText(content, "two latest") || proof.displaysText(content, "one unrelated"))
                    return;
                proof.click(removeAll);
                break;
            case 2:
                if (!cancel.visible || !proof.displaysText(content, "Remove all clipboard history?"))
                    return;
                proof.capture("clipboard-remove-all-confirmation");
                proof.click(cancel);
                break;
            case 3:
                if (cancel.visible || !proof.displaysText(content, "two latest"))
                    return;
                console.log("Cancel leaves the filtered history intact.");
                proof.click(removeAll);
                break;
            case 4:
                if (!cancel.visible)
                    return;
                proof.click(removeAll);
                break;
            case 5:
                if (!proof.displaysText(content, "Clipboard history is empty") || removeAll.enabled)
                    return;
                proof.capture("clipboard-removed-all");
                console.log("PASS: Remove all clears the history and leaves the overlay open.");
                Qt.quit();
                break;
            }
            proof.step++;
        }
    }
}
