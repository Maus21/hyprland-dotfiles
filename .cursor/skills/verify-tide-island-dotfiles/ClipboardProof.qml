import QtQuick
import QtTest
import Quickshell

Scope {
    id: proof
    property int step: 0
    property bool closed: false
    readonly property string evidence: Quickshell.env("TIDE_PROOF_EVIDENCE")

    function displaysText(item, text) {
        return (item.visible && item.text === text)
            || item.children.some(child => displaysText(child, text));
    }

    function capture(name) {
        images.grabImage(window.contentItem).save(evidence + "/" + name + ".png");
    }

    function typeText(text) {
        for (const character of text)
            keyboard.keyClickChar(character, Qt.NoModifier, -1);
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

        TestEvent { id: keyboard }
        TestResult { id: images }
    }

    Timer {
        interval: 50
        repeat: true
        running: true
        onTriggered: {
            switch (proof.step) {
            case 0:
                if (!window.active || !proof.displaysText(window.contentItem, "one unrelated")
                        || !proof.displaysText(window.contentItem, "two latest"))
                    return;
                proof.capture("clipboard-history");
                console.log("Type a query with no matches.");
                proof.typeText("missing");
                break;
            case 1:
                if (!proof.displaysText(window.contentItem, "No matches"))
                    return;
                proof.capture("clipboard-no-match");
                console.log("Replace the query with two.");
                keyboard.keyClick(Qt.Key_A, Qt.ControlModifier, -1);
                proof.typeText("two");
                break;
            case 2:
                if (!proof.displaysText(window.contentItem, "two <b>kept</b>")
                        || proof.displaysText(window.contentItem, "one unrelated"))
                    return;
                console.log("Move to the second result with Down.");
                keyboard.keyClick(Qt.Key_Down, Qt.NoModifier, -1);
                break;
            case 3:
                proof.capture("clipboard-selected");
                console.log("Press Enter to copy the selected result.");
                keyboard.keyClick(Qt.Key_Return, Qt.NoModifier, -1);
                break;
            case 4:
                if (!proof.closed)
                    return;
                console.log("PASS: Clipboard closed after copying the filtered entry.");
                Qt.quit();
                break;
            }
            proof.step++;
        }
    }
}
