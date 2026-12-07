pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Io

FocusScope {
    id: root

    signal closeRequested

    property string textFontFamily: ""
    property color panelColor: "#12151e"
    property color moduleColor: "#181b24"
    property color moduleHover: "#202633"
    property color borderColor: "#3d4256"
    property color accentColor: "#ff4f7b"
    property color textPrimary: "#d8e7ef"
    property color textSecondary: "#7f8497"
    property color selectedTextColor: "#12151e"
    property var entries: []
    property string errorMessage: ""
    property bool confirmingRemoval: false
    readonly property bool busy: listProcess.running || restoreProcess.running || removeProcess.running || removeAllProcess.running
    readonly property var filteredEntries: {
        const query = searchField.text.trim().toLowerCase();
        return query === "" ? entries : entries.filter(entry => entry.preview.toLowerCase().includes(query));
    }

    anchors.fill: parent
    focus: true
    Keys.onEscapePressed: {
        if (root.confirmingRemoval)
            root.confirmingRemoval = false;
        else
            root.closeRequested();
    }

    function moveSelection(offset) {
        if (history.count === 0)
            return;
        history.currentIndex = Math.max(0, Math.min(history.count - 1, history.currentIndex + offset));
        history.positionViewAtIndex(history.currentIndex, ListView.Contain);
    }

    function restoreEntry(entry) {
        if (!entry || busy || confirmingRemoval)
            return;
        errorMessage = "";
        restoreProcess.command = [
            "bash", "-o", "pipefail", "-c", 'cliphist decode "$1" | wl-copy',
            "tide-clipboard", entry.entryId
        ];
        restoreProcess.running = true;
    }

    function removeEntry(entry) {
        if (!entry || busy || confirmingRemoval)
            return;

        errorMessage = "";
        removeProcess.entryId = entry.entryId;
        removeProcess.running = true;
    }

    function forgetEntry(entryId) {
        const index = history.currentIndex;
        const selected = filteredEntries[index];
        entries = entries.filter(entry => entry.entryId !== entryId);

        const retainedIndex = selected
            ? filteredEntries.findIndex(entry => entry.entryId === selected.entryId)
            : -1;
        history.currentIndex = retainedIndex >= 0 ? retainedIndex : Math.min(index, filteredEntries.length - 1);
        if (history.currentIndex >= 0)
            history.positionViewAtIndex(history.currentIndex, ListView.Contain);
    }

    Rectangle {
        anchors.fill: parent
        radius: 24
        color: root.panelColor
        border.width: 1
        border.color: root.borderColor
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 12

        RowLayout {
            Layout.fillWidth: true

            Text {
                Layout.fillWidth: true
                text: root.confirmingRemoval ? "Remove all clipboard history?" : "Clipboard"
                color: root.textPrimary
                elide: Text.ElideRight
                font.family: root.textFontFamily
                font.pixelSize: 17
                font.weight: Font.DemiBold
            }

            Text {
                text: "Enter to copy · Shift+Delete to remove"
                visible: !root.confirmingRemoval
                Layout.maximumWidth: root.width * 0.5
                elide: Text.ElideRight
                color: root.textSecondary
                font.family: root.textFontFamily
                font.pixelSize: 12
            }

            Repeater {
                model: ["Cancel", "Remove all"]

                delegate: Button {
                    id: button
                    required property int index
                    required property string modelData
                    readonly property bool cancels: index === 0
                    objectName: cancels ? "cancelClipboardRemoval" : "removeAllClipboardEntries"
                    text: modelData
                    visible: !cancels || root.confirmingRemoval
                    highlighted: !cancels && root.confirmingRemoval
                    enabled: cancels || (root.entries.length > 0 && !root.busy)
                    focusPolicy: Qt.TabFocus
                    leftPadding: 10
                    rightPadding: 10
                    topPadding: 5
                    bottomPadding: 5

                    contentItem: Text {
                        text: button.text
                        color: button.highlighted ? root.selectedTextColor : root.textPrimary
                        font.family: root.textFontFamily
                        font.pixelSize: 12
                        opacity: button.enabled ? 1 : 0.45
                    }

                    background: Rectangle {
                        radius: 7
                        color: button.highlighted ? root.accentColor : (button.hovered ? root.moduleHover : root.moduleColor)
                        border.width: button.activeFocus ? 1 : 0
                        border.color: root.accentColor
                    }

                    onClicked: {
                        if (root.confirmingRemoval) {
                            root.confirmingRemoval = false;
                            if (!cancels)
                                removeAllProcess.running = true;
                            searchField.forceActiveFocus();
                        } else {
                            root.errorMessage = "";
                            root.confirmingRemoval = true;
                        }
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 44
            radius: 14
            color: root.moduleColor
            border.width: 1
            border.color: searchField.activeFocus ? root.accentColor : root.borderColor

            Text {
                anchors.fill: searchField
                verticalAlignment: Text.AlignVCenter
                text: "Search clipboard history..."
                visible: searchField.text === ""
                color: root.textSecondary
                font.family: root.textFontFamily
                font.pixelSize: 15
            }

            TextInput {
                id: searchField
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                verticalAlignment: TextInput.AlignVCenter
                color: root.textPrimary
                selectionColor: root.accentColor
                selectedTextColor: root.selectedTextColor
                font.family: root.textFontFamily
                font.pixelSize: 15
                clip: true
                focus: true
                selectByMouse: true

                Keys.onUpPressed: root.moveSelection(-1)
                Keys.onDownPressed: root.moveSelection(1)
                Keys.onReturnPressed: root.restoreEntry(root.filteredEntries[history.currentIndex])
                Keys.onEnterPressed: root.restoreEntry(root.filteredEntries[history.currentIndex])
                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Delete && event.modifiers === Qt.ShiftModifier) {
                        root.removeEntry(root.filteredEntries[history.currentIndex]);
                        event.accepted = true;
                    }
                }
            }
        }

        ListView {
            id: history
            objectName: "clipboardHistory"
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 6
            boundsBehavior: Flickable.StopAtBounds
            model: root.filteredEntries
            onModelChanged: currentIndex = 0

            ScrollBar.vertical: ScrollBar {
                id: historyScrollBar
                objectName: "clipboardScrollPill"

                policy: ScrollBar.AsNeeded
                active: true
                focusPolicy: Qt.NoFocus
                visible: history.contentHeight > history.height
                width: 8
                minimumSize: Math.min(1, 30 / Math.max(1, height))

                background: Rectangle {
                    implicitWidth: 4
                    radius: 2
                    color: root.borderColor
                    opacity: 0.7
                }

                contentItem: Rectangle {
                    implicitWidth: 6
                    radius: 3
                    color: root.accentColor
                    opacity: historyScrollBar.pressed || historyScrollBar.hovered ? 1 : 0.82

                    Behavior on opacity { NumberAnimation { duration: 120 } }
                }
            }

            delegate: Rectangle {
                id: row

                required property var modelData
                readonly property bool selected: ListView.isCurrentItem
                width: history.width - (historyScrollBar.visible ? 14 : 0)
                height: 38
                radius: 10
                color: selected ? root.accentColor
                    : rowMouse.containsMouse ? root.moduleHover : "transparent"

                Text {
                    anchors.left: parent.left
                    anchors.right: removeButton.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.leftMargin: 12
                    anchors.rightMargin: 6
                    verticalAlignment: Text.AlignVCenter
                    text: row.modelData.preview
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: row.selected ? root.selectedTextColor : root.textPrimary
                    font.family: root.textFontFamily
                    font.pixelSize: 14
                }

                MouseArea {
                    id: rowMouse
                    anchors.left: parent.left
                    anchors.right: removeButton.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.restoreEntry(row.modelData)
                }

                Rectangle {
                    id: removeButton
                    objectName: "removeClipboardEntry"

                    anchors.right: parent.right
                    anchors.rightMargin: 4
                    anchors.verticalCenter: parent.verticalCenter
                    width: 30
                    height: 30
                    radius: 8
                    color: removeMouse.containsMouse ? root.moduleColor : "transparent"

                    Accessible.role: Accessible.Button
                    Accessible.name: "Remove from clipboard history"
                    Accessible.onPressAction: root.removeEntry(row.modelData)

                    Text {
                        anchors.centerIn: parent
                        text: "×"
                        color: removeMouse.containsMouse ? root.textPrimary
                            : (row.selected ? root.selectedTextColor : root.textSecondary)
                        font.pixelSize: 20
                    }

                    MouseArea {
                        id: removeMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.removeEntry(row.modelData)
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                visible: history.count === 0 && root.errorMessage === ""
                text: listProcess.running ? "Loading history..."
                    : root.entries.length === 0 ? "Clipboard history is empty" : "No matches"
                color: root.textSecondary
                font.family: root.textFontFamily
                font.pixelSize: 14
            }
        }

        Text {
            Layout.fillWidth: true
            visible: root.errorMessage !== ""
            text: root.errorMessage
            color: root.textPrimary
            font.family: root.textFontFamily
            font.pixelSize: 14
        }
    }

    Process {
        id: removeAllProcess
        command: ["cliphist", "wipe"]
        onExited: exitCode => {
            if (exitCode !== 0) {
                root.errorMessage = "Could not remove clipboard history.";
                return;
            }

            root.entries = [];
            searchField.clear();
            listProcess.running = true;
        }
    }

    Process {
        id: removeProcess

        property string entryId: ""
        command: [
            "bash", "-o", "pipefail", "-c", 'printf "%s\\n" "$1" | cliphist delete',
            "tide-clipboard", entryId
        ]
        onExited: exitCode => {
            if (exitCode === 0)
                root.forgetEntry(entryId);
            else
                root.errorMessage = "Could not remove this item.";
        }
    }

    Process {
        id: listProcess
        command: ["cliphist", "list"]
        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                const entries = [];
                for (const line of text.split("\n")) {
                    const separator = line.indexOf("\t");
                    const entryId = line.slice(0, separator);
                    if (separator > 0 && /^\d+$/.test(entryId))
                        entries.push({ entryId, preview: line.slice(separator + 1) || "Clipboard item" });
                }
                root.entries = entries;
            }
        }
        stderr: StdioCollector { id: listErrors }
        onExited: exitCode => {
            if (exitCode !== 0 && !listErrors.text.includes("please store something first"))
                root.errorMessage = "Could not load clipboard history.";
        }
    }

    Process {
        id: restoreProcess
        onExited: exitCode => {
            if (exitCode === 0)
                root.closeRequested();
            else
                root.errorMessage = "Could not copy this item.";
        }
    }
}
