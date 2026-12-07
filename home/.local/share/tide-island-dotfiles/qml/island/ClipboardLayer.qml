import QtQuick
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
    readonly property var filteredEntries: {
        const query = searchField.text.trim().toLowerCase();
        return query === "" ? entries : entries.filter(entry => entry.preview.toLowerCase().includes(query));
    }

    anchors.fill: parent
    focus: true
    Keys.onEscapePressed: root.closeRequested()

    function moveSelection(offset) {
        if (history.count === 0)
            return;
        history.currentIndex = Math.max(0, Math.min(history.count - 1, history.currentIndex + offset));
        history.positionViewAtIndex(history.currentIndex, ListView.Contain);
    }

    function restoreEntry(entry) {
        if (!entry || restoreProcess.running)
            return;
        errorMessage = "";
        restoreProcess.command = [
            "bash", "-o", "pipefail", "-c", 'cliphist decode "$1" | wl-copy',
            "tide-clipboard", entry.entryId
        ];
        restoreProcess.running = true;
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
                text: "Clipboard"
                color: root.textPrimary
                font.family: root.textFontFamily
                font.pixelSize: 17
                font.weight: Font.DemiBold
            }

            Text {
                text: "Enter to copy"
                color: root.textSecondary
                font.family: root.textFontFamily
                font.pixelSize: 12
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
            }
        }

        ListView {
            id: history
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 6
            model: root.filteredEntries
            onModelChanged: currentIndex = 0

            delegate: Rectangle {
                required property var modelData
                width: history.width
                height: 38
                radius: 10
                color: ListView.isCurrentItem ? root.accentColor
                    : rowMouse.containsMouse ? root.moduleHover : "transparent"

                Text {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    verticalAlignment: Text.AlignVCenter
                    text: parent.modelData.preview
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: parent.ListView.isCurrentItem ? root.selectedTextColor : root.textPrimary
                    font.family: root.textFontFamily
                    font.pixelSize: 14
                }

                MouseArea {
                    id: rowMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.restoreEntry(parent.modelData)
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
