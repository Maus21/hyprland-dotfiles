import QtQuick
import QtQuick.Shapes
import Quickshell.Bluetooth
import Quickshell.Io
import Quickshell.Services.Pipewire
import IslandBackend
import "../connectivity" as Connectivity

Item {
    id: controlCenter

    Connectivity.NetworkStatus {
        id: networkStatus
    }

    Connections {
        target: networkStatus
        function onEthernetConnectedChanged() {
            if (networkStatus.ethernetConnected)
                controlCenter.ethernetCardPinned = false;
        }
    }

    signal connectivityPanelRequested(string kind, bool open)
    signal focusModeChanged(bool enabled)
    signal nightLightModeChanged(bool enabled)
    signal requestNotification(string appName, string summary, string body)

    readonly property var userConfig: UserConfig

    property bool showCondition: false
    property string iconFontFamily: userConfig.iconFontFamily
    property string textFontFamily: userConfig.textFontFamily
    property string heroFontFamily: userConfig.heroFontFamily
    // ... rest of properties ...

    scale: showCondition ? 1.0 : 0.12
    transformOrigin: Item.Top

    Behavior on scale {
        NumberAnimation {
            duration: 400
            easing.type: Easing.OutQuint
        }
    }
    property string currentTime: "00:00"
    property string currentDateLabel: ""
    property int batteryCapacity: 0
    property bool isCharging: false
    property real volumeLevel: -1
    property real brightnessLevel: -1
    property int sliderIntroDelay: 400
    property int currentWorkspace: 1
    property string currentTrack: ""
    property string currentArtist: ""

    property real localVolume: 0.5
    property real localBrightness: 0.5
    property real displayedVolume: 0.5
    property real displayedBrightness: 0.5
    property real pendingVolume: 0.5
    property real pendingBrightness: 0.5
    property real lastAppliedVolume: -1
    property real lastAppliedBrightness: -1
    property bool brightnessSetterRunning: false
    property bool volumeSetterRunning: false
    property bool sliderIntroPending: false
    property bool audioOutputDrawerOpen: false
    property bool wifiPanelOpen: false
    property bool ethernetCardPinned: false
    property bool bluetoothPanelOpen: false
    property bool batteryDrawerOpen: false
    property bool batteryDrawerDragging: false
    property real batteryDrawerProgress: 0
    property bool batteryDrawerSettling: false
    readonly property bool batteryDrawerMoving: batteryDrawerDragging
        || batteryDrawerSettling
        || batteryDrawerProgressAnimation.running
    property bool batteryModeBusy: false
    property bool batteryModeStateRunning: false
    property bool batteryModeSetterRunning: false
    property bool batteryModeSliderDragging: false
    property bool batteryTlpAvailable: false
    property bool batteryTlpChecked: false
    property int batteryModeIndex: 1
    property int batteryModeAppliedIndex: 1
    property int batteryModePendingIndex: 1
    property real batteryModeDragOffset: 0
    property string batteryModeInfoMessage: ""
    property string batteryModeError: ""
    property string batteryModeLastCommandOutput: ""
    property string batteryModeStateOutput: ""
    property string batteryModeStateError: ""
    property int batteryModeRefreshPollsRemaining: 0
    property bool nightLightEnabled: false
    property bool nightLightBusy: false
    property int nightLightTemperature: 4500
    readonly property bool hyprlandNightLight: CompositorBackend.compositor === "hyprland"
    property bool focusEnabled: false
    property bool focusBusy: false

    property string wifiLocalInfoMessage: ""
    property string wifiLocalError: ""
    property string wifiPendingPasswordSsid: ""
    property string wifiPendingPasswordValue: ""

    property string bluetoothInfoMessage: ""
    property string bluetoothError: ""
    property string bluetoothPairAndConnectPath: ""
    property string bluetoothPendingSecretValue: ""
    property string bluetoothSelectedDevicePath: ""
    property var bluetoothFallbackBatteryLevels: ({})
    property var bluetoothBatteryScanPending: ({})
    readonly property var wifiController: WifiController
    readonly property bool wifiControllerReady: !!wifiController
        && typeof wifiController.refreshState === "function"
        && typeof wifiController.setEnabled === "function"
    readonly property var bluetoothPairingAgent: BluetoothPairingAgent
    readonly property bool bluetoothPairingAgentReady: !!bluetoothPairingAgent
        && typeof bluetoothPairingAgent.cancelRequest === "function"
    readonly property var wifiNetworks: wifiControllerReady ? wifiController.networks : null

    readonly property real sliderKnobSize: 24
    property color panelColor: "#12151e"
    property color moduleColor: "#181b24"
    property color moduleHover: "#202633"
    property color trackColor: "#3d4256"
    property color textPrimary: "#d8e7ef"
    property color textSecondary: "#7f8497"
    property color cardAccent: "#ff4f7b"
    property color cardAccentAlt: "#67c7ea"
    property color selectedTextColor: "#12151e"
    property color errorColor: "#bf616a"
    property color warningColor: "#ebcb8b"
    property color successColor: "#a3be8c"
    readonly property color cardAccentPressed: Qt.darker(cardAccent, 1.18)
    readonly property color cardFillActive: Qt.tint(moduleColor, Qt.rgba(1, 1, 1, 0.08))
    readonly property color cardFillHover: moduleHover
    readonly property color buttonFill: textPrimary
    readonly property color buttonFillHover: Qt.lighter(textPrimary, 1.08)
    readonly property color buttonFillPressed: Qt.darker(textPrimary, 1.14)
    readonly property string wifiGlyph: ""
    readonly property string ethernetGlyph: ""
    readonly property string bluetoothGlyph: ""
    readonly property string chargingIconGlyph: "\uf0e7"
    readonly property string brightnessIconGlyph: "\u{F00DF}"
    readonly property string volumeIconGlyph: "\u{F057E}"
    readonly property string nightLightGlyph: "\uf186"
    readonly property var batteryModeGlyphs: ["", "", ""]
    readonly property real batteryDrawerHandleHeight: 20
    readonly property real batteryDrawerContentGap: 8
    readonly property real batteryModeCardHeight: 80
    readonly property real roundToggleButtonSize: 58
    readonly property real roundToggleButtonGap: 18
    readonly property var audioOutputValues: Pipewire.nodes.values.filter(function(node) {
        return node && node.isSink && !node.isStream && node.audio;
    })
    readonly property int audioOutputVisibleRows: Math.max(1, Math.min(4, audioOutputValues.length))
    readonly property real audioOutputDrawerHeight: audioOutputDrawerOpen
        ? 16 + audioOutputVisibleRows * 38
        : 0
    readonly property real audioOutputMaximumExtraHeight: 12 + 16 + 4 * 38
    readonly property real controlCenterExtraHeight: 12 + batteryDrawerHandleHeight
        + batteryDrawerProgress * (batteryDrawerContentGap + batteryModeCardHeight)
        + (audioOutputDrawerOpen ? 12 + audioOutputDrawerHeight : 0)
    readonly property real controlCenterMaximumExtraHeight: 12 + batteryDrawerHandleHeight
        + batteryDrawerContentGap + batteryModeCardHeight
        + audioOutputMaximumExtraHeight
    readonly property bool bluetoothAvailable: !!bluetoothAdapter
    readonly property var bluetoothAdapter: Bluetooth.defaultAdapter
    readonly property var bluetoothDeviceValues: bluetoothAdapter ? bluetoothAdapter.devices.values : []
    readonly property var bluetoothConnectedDevices: bluetoothEnabled
        ? bluetoothDeviceValues.filter(device => device && device.connected)
        : []
    readonly property int bluetoothSelectedDeviceIndex: Math.max(0,
        bluetoothConnectedDevices.findIndex(device => device.dbusPath === bluetoothSelectedDevicePath))
    readonly property var bluetoothSelectedDevice: bluetoothConnectedDevices[bluetoothSelectedDeviceIndex] || null
    readonly property bool wifiSupported: wifiControllerReady ? !!wifiController.supported : false
    readonly property bool wifiReadOnly: wifiControllerReady ? !!wifiController.readOnly : true
    readonly property bool wifiAvailable: wifiControllerReady ? !!wifiController.available : false
    readonly property bool wifiEnabled: wifiControllerReady ? !!wifiController.enabled : false
    readonly property bool wifiBusy: wifiControllerReady ? !!wifiController.busy : false
    readonly property bool wifiListRunning: wifiControllerReady ? !!wifiController.scanning : false
    readonly property string wifiCurrentSsid: wifiControllerReady ? trimString(wifiController.currentSsid) : ""
    readonly property string wifiInfoMessage: wifiLocalInfoMessage.length > 0
        ? wifiLocalInfoMessage
        : (wifiControllerReady ? trimString(wifiController.infoMessage) : "")
    readonly property string wifiError: wifiLocalError.length > 0
        ? wifiLocalError
        : (wifiControllerReady ? trimString(wifiController.errorMessage) : "")
    readonly property string wifiUnsupportedReason: wifiControllerReady
        ? trimString(wifiController.unsupportedReason)
        : "Wi-Fi controls are unavailable in this Tide Island build."
    readonly property string wifiAvailabilityMessage: {
        if (wifiUnsupportedReason.length > 0) return wifiUnsupportedReason;
        if (wifiSupported && !wifiAvailable) return "No Wi-Fi device is available.";
        return "";
    }
    readonly property bool bluetoothEnabled: bluetoothAdapter ? bluetoothAdapter.enabled : false
    readonly property bool bluetoothBusy: bluetoothAdapter
        ? bluetoothAdapter.state === BluetoothAdapterState.Enabling
            || bluetoothAdapter.state === BluetoothAdapterState.Disabling
        : false
    readonly property bool bluetoothPairingActive: bluetoothPairingAgentReady ? !!bluetoothPairingAgent.requestActive : false
    readonly property bool bluetoothPairingRequiresInput: bluetoothPairingAgentReady ? !!bluetoothPairingAgent.requestRequiresInput : false
    readonly property bool bluetoothPairingNumericInput: bluetoothPairingAgentReady ? !!bluetoothPairingAgent.requestNumericInput : false
    readonly property bool bluetoothPairingRequiresConfirmation: bluetoothPairingAgentReady ? !!bluetoothPairingAgent.requestRequiresConfirmation : false
    readonly property string bluetoothPairingTitle: bluetoothPairingAgentReady ? trimString(bluetoothPairingAgent.promptTitle) : ""
    readonly property string bluetoothPairingMessage: bluetoothPairingAgentReady ? trimString(bluetoothPairingAgent.promptMessage) : ""
    readonly property string bluetoothPairingDisplayedCode: bluetoothPairingAgentReady ? trimString(bluetoothPairingAgent.displayedCode) : ""
    readonly property bool hasConnectivityPrompt: wifiPendingPasswordSsid.length > 0 || bluetoothPairingActive
    readonly property bool anyConnectivityPanelOpen: wifiPanelOpen || bluetoothPanelOpen
    readonly property string wifiStatusText: wifiControllerReady
        ? trimString(wifiController.statusText) : "Unavailable"
    readonly property bool ethernetConnected: networkStatus.ethernetConnected
    readonly property string ethernetDevice: networkStatus.ethernetDevice
    readonly property string ethernetConnection: networkStatus.ethernetConnection
    readonly property bool ethernetBusy: networkStatus.ethernetBusy
    readonly property string ethernetError: networkStatus.ethernetError
    readonly property bool networkCardUsesEthernet: networkStatus.ethernetConnected
        || (networkStatus.ethernetDevice.length > 0 && (ethernetCardPinned || !networkStatus.wifiConnected))
    readonly property bool networkCardEnabled: networkCardUsesEthernet
        ? networkStatus.ethernetConnected : wifiEnabled
    readonly property string networkCardGlyph: networkCardUsesEthernet ? ethernetGlyph : wifiGlyph
    readonly property string networkCardTitle: networkCardUsesEthernet ? "Ethernet" : "Wi-Fi"
    readonly property string networkCardStatusText: networkCardUsesEthernet
        ? (networkStatus.ethernetConnected ? networkStatus.statusText : "Disconnected")
        : wifiStatusText
    readonly property string bluetoothStatusText: bluetoothSelectedDevice
        ? bluetoothDeviceName(bluetoothSelectedDevice) : buildBluetoothIdleStatusText()
    readonly property int bluetoothStatusBatteryPercent: bluetoothBatteryPercent(bluetoothSelectedDevice)
    readonly property string bluetoothAvailabilityMessage: bluetoothAvailable ? "" : "No Bluetooth adapter is available."
    readonly property string batteryModeStatusText: buildBatteryModeStatusText()
    readonly property bool tlpControlsEnabled: trimString(userConfig.tlpPermissionMode) !== "skip"

    function clamp01(value) {
        return Math.max(0, Math.min(1, value));
    }

    function trimString(value) {
        if (value === undefined || value === null) return "";
        return String(value).trim();
    }

    function audioOutputLabel(node) {
        if (!node) return "No output";

        const description = trimString(node.description);
        if (description.length > 0) return description;

        const nickname = trimString(node.nickname);
        if (nickname.length > 0) return nickname;

        const name = trimString(node.name);
        return name.length > 0 ? name : "Audio output";
    }

    function selectAudioOutput(node) {
        if (!node) return;

        Pipewire.preferredDefaultAudioSink = node;
        audioOutputDrawerOpen = false;
        audioOutputRefreshTimer.restart();
        requestNotification("Sound", "Audio output changed", audioOutputLabel(node));
    }

    function batteryModeLabel(index) {
        if (index <= 0) return "Power Saver";
        if (index >= 2) return "Performance";
        return "Balanced";
    }

    function batteryModeCommand(index) {
        if (index <= 0) return "power-saver";
        if (index >= 2) return "performance";
        return "balanced";
    }

    function batteryModeIndexForCommand(command) {
        const normalized = trimString(command).toLowerCase();
        if (normalized === "power-saver" || normalized === "bat") return 0;
        if (normalized === "performance" || normalized === "ac") return 2;
        return 1;
    }

    function setBatteryModeVisualIndex(index, animate) {
        const nextIndex = Math.max(0, Math.min(2, index));
        batteryModeIndex = nextIndex;
    }

    function setBatteryDrawerOpen(open) {
        const nextOpen = !!open;
        batteryDrawerOpen = nextOpen;
        batteryDrawerSettling = true;
        batteryDrawerProgress = nextOpen ? 1 : 0;
        batteryDrawerSettleTimer.restart();
        if (nextOpen && tlpControlsEnabled && !batteryTlpChecked)
            refreshBatteryModeState();
    }

    function toggleBatteryDrawer() {
        setBatteryDrawerOpen(!batteryDrawerOpen);
    }

    function refreshBatteryModeState() {
        if (batteryModeStateRunning)
            return;

        batteryModeStateRunning = true;
        batteryModeStateOutput = "";
        batteryModeStateError = "";
        powerProfileStateProcess.running = true;
    }

    function applyBatteryModeState(available, profile, output, errorString) {
        batteryModeStateRunning = false;
        batteryTlpChecked = true;
        batteryTlpAvailable = !!available;

        if (!batteryTlpAvailable) {
            batteryModeBusy = false;
            batteryModeError = trimString(errorString).length > 0 ? errorString : "Power profiles are unavailable.";
            setBatteryModeVisualIndex(batteryModeAppliedIndex, true);
            return;
        }

        if (batteryModeError === "Power profiles are unavailable.")
            batteryModeError = "";

        const resolvedProfile = trimString(profile);

        if (resolvedProfile.length > 0) {
            const nextIndex = batteryModeIndexForCommand(resolvedProfile);
            batteryModeAppliedIndex = nextIndex;
            setBatteryModeVisualIndex(nextIndex, true);

            if (batteryModeRefreshPollsRemaining > 0 && nextIndex === batteryModePendingIndex) {
                batteryModeRefreshPollsRemaining = 0;
                batteryModeRefreshTimer.stop();
                batteryModeError = "";
                batteryModeInfoMessage = batteryModeLabel(nextIndex) + " active.";
            }
        }
    }

    function buildBatteryModeStatusText() {
        if (batteryModeBusy) return "Applying " + batteryModeLabel(batteryModePendingIndex);
        if (trimString(userConfig.tlpPermissionMode) === "skip") return "Power profiles disabled";
        if (!batteryTlpChecked) return "Checking power profiles";
        if (!batteryTlpAvailable) return "Power profiles unavailable";
        return batteryModeLabel(batteryModeIndex);
    }

    function rollbackBatteryMode(message) {
        batteryModeBusy = false;
        batteryModeError = message;
        batteryModeInfoMessage = "";
        batteryModeDragOffset = 0;
        setBatteryModeVisualIndex(batteryModeAppliedIndex, true);
    }

    function classifyBatteryModeFailure(exitCode) {
        const details = trimString(batteryModeLastCommandOutput).toLowerCase();

        if (exitCode === 127)
            return "powerprofilesctl is not installed.";
        if (details.indexOf("not authorized") >= 0 || details.indexOf("permission denied") >= 0)
            return "Power profile permission was denied by the system.";
        if (details.indexOf("failed to communicate") >= 0 || details.indexOf("unavailable") >= 0)
            return "power-profiles-daemon is unavailable.";
        return "The system could not apply that power profile.";
    }

    function queueBatteryModeStateRefresh(polls) {
        batteryModeRefreshPollsRemaining = Math.max(0, polls);
        if (batteryModeRefreshPollsRemaining > 0)
            batteryModeRefreshTimer.restart();
        else
            batteryModeRefreshTimer.stop();
    }

    function selectBatteryMode(index) {
        if (batteryModeBusy) {
            if (batteryModeSetterRunning)
                powerProfileSetProcess.running = false;
            batteryModeBusy = false;
            batteryModeSetterRunning = false;
        }

        queueBatteryModeStateRefresh(0);

        const nextIndex = Math.max(0, Math.min(2, index));

        if (trimString(userConfig.tlpPermissionMode) === "skip") {
            rollbackBatteryMode("Power profile switching is disabled in Settings.");
            return;
        }

        if (!batteryTlpChecked) {
            refreshBatteryModeState();
            rollbackBatteryMode("Checking power profiles. Try again in a moment.");
            return;
        }

        if (!batteryTlpAvailable) {
            rollbackBatteryMode("Power profiles are unavailable.");
            return;
        }

        if (nextIndex === batteryModeAppliedIndex) {
            batteryModeError = "";
            batteryModeInfoMessage = batteryModeLabel(nextIndex) + " active.";
            setBatteryModeVisualIndex(nextIndex, true);
            return;
        }

        batteryModePendingIndex = nextIndex;
        batteryModeBusy = true;
        batteryModeSetterRunning = true;
        batteryModeError = "";
        batteryModeInfoMessage = "Applying " + batteryModeLabel(nextIndex) + "...";
        setBatteryModeVisualIndex(nextIndex, true);
        batteryModeLastCommandOutput = "";
        powerProfileSetProcess.command = ["powerprofilesctl", "set", batteryModeCommand(nextIndex)];
        powerProfileSetProcess.running = true;
    }

    function finishBatteryModeApply(success, exitCode, output, errorString) {
        batteryModeSetterRunning = false;
        batteryModeBusy = false;
        batteryModeLastCommandOutput = trimString(output);
        if (batteryModeLastCommandOutput.length === 0)
            batteryModeLastCommandOutput = trimString(errorString);

        if (!success) {
            rollbackBatteryMode(classifyBatteryModeFailure(exitCode));
            return;
        }

        batteryModeAppliedIndex = batteryModePendingIndex;
        batteryModeError = "";
        batteryModeInfoMessage = batteryModeLabel(batteryModeAppliedIndex) + " active.";
        setBatteryModeVisualIndex(batteryModeAppliedIndex, true);
        refreshBatteryModeState();
    }

    function toggleNightLight() {
        if (nightLightBusy)
            return;

        nightLightBusy = true;
        if (nightLightEnabled) {
            nightLightDisableProcess.running = true;
        } else {
            nightLightEnableProcess.running = true;
        }
    }

    function toggleFocus() {
        if (focusBusy)
            return;

        focusBusy = true;
        focusEnabled = !focusEnabled;
        focusModeChanged(focusEnabled);
        requestNotification("Focus", focusEnabled ? "Focus enabled" : "Focus disabled",
            focusEnabled ? "Notifications paused" : "");
        focusBusy = false;
    }

    function clearWifiPrompt() {
        wifiPendingPasswordSsid = "";
        wifiPendingPasswordValue = "";
        wifiLocalInfoMessage = "";
        wifiLocalError = "";
    }

    function clearWifiMessages() {
        wifiLocalInfoMessage = "";
        wifiLocalError = "";
        if (wifiControllerReady && typeof wifiController.clearMessages === "function")
            wifiController.clearMessages();
    }

    function clearBluetoothMessages() {
        bluetoothInfoMessage = "";
        bluetoothError = "";
    }

    function submitBluetoothPairingSecret() {
        if (!bluetoothPairingAgentReady || !bluetoothPairingRequiresInput)
            return;

        const secret = trimString(bluetoothPendingSecretValue);
        if (!secret) {
            bluetoothError = bluetoothPairingNumericInput
                ? "Enter the 6-digit passkey first."
                : "Enter the PIN first.";
            return;
        }

        if (bluetoothPairingNumericInput && !/^\d{1,6}$/.test(secret)) {
            bluetoothError = "Passkeys must be 1 to 6 digits.";
            return;
        }

        bluetoothError = "";
        bluetoothPairingAgent.submitSecret(secret);
        bluetoothPendingSecretValue = "";
    }

    function confirmBluetoothPairing() {
        if (!bluetoothPairingAgentReady)
            return;

        bluetoothError = "";
        bluetoothPairingAgent.confirmRequest();
    }

    function cancelBluetoothPairing() {
        if (!bluetoothPairingAgentReady)
            return;

        bluetoothPairingAgent.cancelRequest();
        bluetoothPendingSecretValue = "";
    }

    function isConnectivityPanelOpen(kind) {
        if (kind === "wifi") return wifiPanelOpen;
        if (kind === "bluetooth") return bluetoothPanelOpen;
        return false;
    }

    function setConnectivityPanelOpen(kind, open, emitSignal) {
        if (emitSignal === undefined)
            emitSignal = true;

        const nextOpen = !!open;
        if (nextOpen && !showCondition)
            return;
        let changed = false;

        if (kind === "wifi") {
            changed = wifiPanelOpen !== nextOpen;
            wifiPanelOpen = nextOpen;

            if (nextOpen) {
                if (showCondition) {
                    requestWifiStateRefresh();
                    if (wifiSupported && wifiEnabled)
                        requestWifiListRefresh(true);
                }
            } else {
                clearWifiPrompt();
                clearWifiMessages();
            }
        } else if (kind === "bluetooth") {
            changed = bluetoothPanelOpen !== nextOpen;
            bluetoothPanelOpen = nextOpen;

            if (!nextOpen) {
                if (bluetoothPairingActive)
                    cancelBluetoothPairing();
                if (bluetoothAdapter && bluetoothAdapter.discovering)
                    bluetoothAdapter.discovering = false;
                bluetoothScanStopTimer.stop();
                bluetoothPairAndConnectPath = "";
                bluetoothPendingSecretValue = "";
                clearBluetoothMessages();
            }
        } else {
            return;
        }

        if (changed && emitSignal)
            connectivityPanelRequested(kind, nextOpen);
    }

    function toggleConnectivityOverlay(kind) {
        setConnectivityPanelOpen(kind, !isConnectivityPanelOpen(kind));
    }

    function closeConnectivityPanels(emitSignals) {
        if (emitSignals === undefined)
            emitSignals = true;

        setConnectivityPanelOpen("wifi", false, emitSignals);
        setConnectivityPanelOpen("bluetooth", false, emitSignals);
        clearWifiPrompt();
        clearWifiMessages();
        clearBluetoothMessages();
    }

    function requestWifiStateRefresh() {
        if (!showCondition || !wifiControllerReady) return;
        wifiController.refreshState();
    }

    function requestWifiListRefresh(rescan) {
        if (!showCondition || !wifiControllerReady) return;
        if (!wifiSupported || !wifiAvailable || !wifiEnabled) return;
        if (typeof wifiController.refreshNetworks === "function")
            wifiController.refreshNetworks(!!rescan);
    }

    function toggleWifiEnabled() {
        clearWifiPrompt();
        clearWifiMessages();
        if (wifiControllerReady)
            wifiController.setEnabled(!wifiEnabled);
    }

    function toggleNetworkCard() {
        if (networkCardUsesEthernet) {
            toggleEthernet();
        } else {
            toggleWifiEnabled();
        }
    }

    function toggleEthernet() {
        if (!networkStatus.managerAvailable || !networkStatus.ethernetDevice || networkStatus.ethernetBusy)
            return;
        if (networkCardUsesEthernet)
            ethernetCardPinned = true;
        networkStatus.toggleEthernet();
    }

    function disconnectWifi() {
        if (!wifiSupported || !wifiAvailable) {
            wifiLocalError = wifiAvailabilityMessage.length > 0 ? wifiAvailabilityMessage : "No Wi-Fi device is available.";
            return;
        }

        clearWifiPrompt();
        clearWifiMessages();
        if (wifiControllerReady && typeof wifiController.disconnectCurrent === "function")
            wifiController.disconnectCurrent();
    }

    function connectWifiNetwork(network) {
        if (!network) return;
        if (!wifiSupported) {
            wifiLocalError = wifiAvailabilityMessage.length > 0 ? wifiAvailabilityMessage : "Wi-Fi control is unavailable.";
            return;
        }
        if (!wifiAvailable) {
            wifiLocalError = wifiAvailabilityMessage.length > 0 ? wifiAvailabilityMessage : "No Wi-Fi device is available.";
            return;
        }
        if (!wifiEnabled) {
            wifiLocalError = "Turn on Wi-Fi first.";
            return;
        }
        if (network.connected) return;

        const ssid = trimString(network.ssid);
        const networkType = trimString(network.type);
        const secure = !!network.secure;
        const savedConnection = !!network.savedConnection;

        if (!ssid) {
            wifiLocalError = "Hidden networks are not supported in this panel yet.";
            return;
        }

        if (!savedConnection && networkType === "wep") {
            wifiLocalError = "WEP networks aren't supported by this panel.";
            return;
        }

        if (!savedConnection && networkType === "8021x") {
            wifiLocalError = "802.1X networks need to be provisioned first.";
            return;
        }

        clearWifiPrompt();
        clearWifiMessages();

        if (savedConnection) {
            if (wifiControllerReady && typeof wifiController.connectToNetwork === "function")
                wifiController.connectToNetwork(ssid);
            return;
        }

        if (!secure) {
            if (wifiControllerReady && typeof wifiController.connectToNetwork === "function")
                wifiController.connectToNetwork(ssid);
            return;
        }

        wifiPendingPasswordSsid = ssid;
        wifiPendingPasswordValue = "";
        wifiLocalInfoMessage = "Enter the password for " + ssid + ".";
    }

    function submitWifiPassword() {
        const ssid = trimString(wifiPendingPasswordSsid);
        if (!ssid) return;

        if (trimString(wifiPendingPasswordValue).length === 0) {
            wifiLocalError = "Enter a password first.";
            return;
        }

        const password = wifiPendingPasswordValue;
        clearWifiPrompt();
        clearWifiMessages();
        if (wifiControllerReady && typeof wifiController.connectToNetwork === "function")
            wifiController.connectToNetwork(ssid, password);
    }

    function applyBrightnessSnapshot(value) {
        if (value >= 0)
            syncBrightnessFromLevel(value);
    }

    function applyVolumeSnapshot(value) {
        if (value >= 0)
            syncVolumeFromLevel(value);
    }

    function flushBrightness(force) {
        const nextValue = clamp01(pendingBrightness);
        if (!force && Math.abs(nextValue - lastAppliedBrightness) < 0.01) return;
        if (brightnessSetterRunning) {
            brightnessApplyTimer.restart();
            return;
        }

        lastAppliedBrightness = nextValue;
        brightnessSetterRunning = true;
        SystemServices.setBrightness(nextValue);
    }

    function queueBrightness(value) {
        localBrightness = clamp01(value);
        if (showCondition && !sliderIntroPending) displayedBrightness = localBrightness;
        pendingBrightness = localBrightness;
        brightnessApplyTimer.restart();
    }

    function flushVolume(force) {
        const nextValue = clamp01(pendingVolume);
        if (!force && Math.abs(nextValue - lastAppliedVolume) < 0.01) return;
        if (volumeSetterRunning) {
            volumeApplyTimer.restart();
            return;
        }

        lastAppliedVolume = nextValue;
        volumeSetterRunning = true;
        SystemServices.setVolume(nextValue);
    }

    function queueVolume(value) {
        localVolume = clamp01(value);
        if (showCondition && !sliderIntroPending) displayedVolume = localVolume;
        pendingVolume = localVolume;
        volumeApplyTimer.restart();
    }

    function syncBrightnessFromLevel(level) {
        if (level < 0) return;
        localBrightness = clamp01(level);
        if (showCondition && !sliderIntroPending) displayedBrightness = localBrightness;
        pendingBrightness = localBrightness;
        lastAppliedBrightness = localBrightness;
    }

    function syncVolumeFromLevel(level) {
        if (level < 0) return;
        localVolume = clamp01(level);
        if (showCondition && !sliderIntroPending) displayedVolume = localVolume;
        pendingVolume = localVolume;
        lastAppliedVolume = localVolume;
    }

    function syncLevelsFromProps() {
        syncBrightnessFromLevel(brightnessLevel);
        syncVolumeFromLevel(volumeLevel);
    }

    function bluetoothDeviceName(device) {
        if (!device) return "Unknown device";
        const preferred = trimString(device.deviceName);
        if (preferred.length > 0) return preferred;

        const alias = trimString(device.name);
        if (alias.length > 0) return alias;

        const address = trimString(device.address);
        return address.length > 0 ? address : "Unknown device";
    }

    function bluetoothDeviceStateText(device) {
        if (!device) return "";
        if (device.pairing) return "Pairing";

        switch (device.state) {
        case BluetoothDeviceState.Connecting:
            return "Connecting";
        case BluetoothDeviceState.Connected:
            return "Connected";
        case BluetoothDeviceState.Disconnecting:
            return "Disconnecting";
        default:
            break;
        }

        if (device.paired || device.bonded) return "Paired";
        return "Available";
    }

    function bluetoothDeviceSubtitle(device) {
        const parts = [];
        const stateLabel = bluetoothDeviceStateText(device);
        if (stateLabel.length > 0) parts.push(stateLabel);
        const batteryPercent = bluetoothBatteryPercent(device);
        if (batteryPercent >= 0) parts.push(batteryPercent + "%");
        else if (device && device.connected) parts.push("Battery unavailable");
        return parts.join(" • ");
    }

    function bluetoothBatteryPercent(device) {
        if (!device) return -1;

        if (device.batteryAvailable) {
            const rawValue = Math.max(0, Number(device.battery) || 0);
            return Math.max(0, Math.min(100, Math.round(rawValue <= 1 ? rawValue * 100 : rawValue)));
        }

        const address = trimString(device.address).toLowerCase();
        if (address.length === 0 || bluetoothFallbackBatteryLevels[address] === undefined)
            return -1;

        return Math.max(0, Math.min(100, Math.round(Number(bluetoothFallbackBatteryLevels[address]))));
    }

    function bluetoothBatteryColor(percent) {
        if (percent <= 20) return errorColor;
        if (percent <= 60) return warningColor;
        return successColor;
    }

    function refreshBluetoothBatteryLevels() {
        if (bluetoothBatteryScanProcess.running)
            return;

        bluetoothBatteryScanPending = ({});
        bluetoothBatteryScanProcess.running = true;
    }

    function recordBluetoothFallbackBattery(line) {
        const fields = trimString(line).split("=");
        if (fields.length !== 2)
            return;

        const address = trimString(fields[0]).toLowerCase();
        const percent = Number(fields[1]);
        if (address.length === 17 && isFinite(percent))
            bluetoothBatteryScanPending[address] = Math.max(0, Math.min(100, Math.round(percent)));
    }

    function bluetoothDeviceMatchesSection(device, section) {
        if (!device) return false;

        const paired = device.paired || device.bonded;
        if (section === "connected") return device.connected;
        if (section === "paired") return !device.connected && paired;
        if (section === "available") return !paired;
        return false;
    }

    function buildBluetoothIdleStatusText() {
        if (!bluetoothAvailable) return "Unavailable";
        if (!bluetoothEnabled) return "Off";
        if (bluetoothAdapter.discovering) return "Scanning";
        return bluetoothBusy ? "Working..." : "On";
    }

    function cycleBluetoothDevice() {
        const devices = bluetoothConnectedDevices;
        if (devices.length < 2) return;

        const nextIndex = (bluetoothSelectedDeviceIndex + 1) % devices.length;
        bluetoothSelectedDevicePath = devices[nextIndex].dbusPath;
    }

    function toggleBluetoothEnabled() {
        if (!bluetoothAdapter) {
            bluetoothError = "No Bluetooth adapter is available.";
            return;
        }

        bluetoothError = "";
        bluetoothInfoMessage = "";
        bluetoothPairAndConnectPath = "";

        if (bluetoothAdapter.discovering)
            bluetoothAdapter.discovering = false;

        bluetoothAdapter.enabled = !bluetoothAdapter.enabled;
    }

    function toggleBluetoothScan() {
        if (!bluetoothAdapter) {
            bluetoothError = "No Bluetooth adapter is available.";
            return;
        }
        if (!bluetoothEnabled) {
            bluetoothError = "Turn on Bluetooth first.";
            return;
        }

        bluetoothError = "";
        if (bluetoothAdapter.discovering) {
            bluetoothAdapter.discovering = false;
            bluetoothInfoMessage = "";
            bluetoothScanStopTimer.stop();
        } else {
            bluetoothAdapter.discovering = true;
            bluetoothInfoMessage = "Scanning for nearby devices...";
            bluetoothScanStopTimer.restart();
        }
    }

    function handleBluetoothDevicePressed(device) {
        if (!device) return;
        if (!bluetoothAdapter || !bluetoothEnabled) {
            bluetoothError = "Turn on Bluetooth first.";
            return;
        }

        bluetoothError = "";

        if (device.connected) {
            bluetoothInfoMessage = "";
            device.disconnect();
            return;
        }

        if (device.paired || device.bonded) {
            bluetoothInfoMessage = "";
            device.connect();
            return;
        }

        bluetoothPairAndConnectPath = device.dbusPath;
        bluetoothInfoMessage = "Pairing " + bluetoothDeviceName(device) + "...";
        device.pair();
    }

    function forgetBluetoothDevice(device) {
        if (!device) return;
        if (bluetoothPairAndConnectPath === device.dbusPath)
            bluetoothPairAndConnectPath = "";
        device.forget();
    }

    anchors.fill: parent
    anchors.margins: 12
    opacity: showCondition ? 1 : 0
    visible: opacity > 0

    onBrightnessLevelChanged: syncBrightnessFromLevel(brightnessLevel)
    onVolumeLevelChanged: syncVolumeFromLevel(volumeLevel)
    onShowConditionChanged: {
        if (showCondition) {
            syncLevelsFromProps();
            sliderIntroPending = true;
            displayedBrightness = localBrightness;
            displayedVolume = localVolume;
            sliderIntroTimer.interval = sliderIntroDelay;
            sliderIntroTimer.restart();
            refreshBatteryModeState();
            refreshBluetoothBatteryLevels();
            requestWifiStateRefresh();
            if (wifiPanelOpen && wifiSupported && wifiEnabled)
                requestWifiListRefresh(true);
        } else {
            sliderIntroTimer.stop();
            sliderIntroPending = false;
            displayedBrightness = localBrightness;
            displayedVolume = localVolume;
            audioOutputDrawerOpen = false;
            closeConnectivityPanels();
        }
    }

    Component.onCompleted: {
        syncLevelsFromProps();
        displayedBrightness = localBrightness;
        displayedVolume = localVolume;
        SystemServices.requestBrightness();
        SystemServices.requestVolume();
        refreshBatteryModeState();
        refreshBluetoothBatteryLevels();
    }

    Behavior on opacity {
        NumberAnimation {
            duration: showCondition ? 240 : 100
            easing.type: Easing.InOutQuad
        }
    }

    Behavior on displayedBrightness {
        enabled: controlCenter.showCondition && !controlCenter.sliderIntroPending && !brightnessCard.pressed

        NumberAnimation {
            duration: 130
            easing.type: Easing.OutCubic
        }
    }

    Behavior on displayedVolume {
        enabled: controlCenter.showCondition && !controlCenter.sliderIntroPending && !volumeCard.pressed

        NumberAnimation {
            duration: 130
            easing.type: Easing.OutCubic
        }
    }

    Behavior on batteryDrawerProgress {
        enabled: !controlCenter.batteryDrawerDragging

        NumberAnimation {
            id: batteryDrawerProgressAnimation
            duration: 240
            easing.type: Easing.OutCubic
        }
    }

    Process {
        id: powerProfileStateProcess
        command: ["powerprofilesctl", "get"]
        running: false

        stdout: SplitParser {
            onRead: data => controlCenter.batteryModeStateOutput = controlCenter.trimString(data)
        }

        stderr: SplitParser {
            onRead: data => controlCenter.batteryModeStateError = controlCenter.trimString(data)
        }

        onExited: function(exitCode) {
            const profile = controlCenter.trimString(controlCenter.batteryModeStateOutput);
            const errorText = exitCode === 0
                ? ""
                : (controlCenter.trimString(controlCenter.batteryModeStateError).length > 0
                    ? controlCenter.batteryModeStateError
                    : "power-profiles-daemon is unavailable.");
            console.info("[PowerProfile] State:", exitCode, profile, errorText);
            controlCenter.applyBatteryModeState(exitCode === 0, profile, profile, errorText);
        }
    }

    Process {
        id: bluetoothBatteryScanProcess
        command: [
            "sh",
            "-c",
            "for battery in /sys/class/power_supply/*; do\n"
                + "  [ -r \"$battery/capacity\" ] || continue\n"
                + "  [ \"$(cat \"$battery/scope\" 2>/dev/null)\" = \"Device\" ] || continue\n"
                + "  identity=\"$(basename \"$battery\") $(readlink -f \"$battery\" 2>/dev/null)\"\n"
                + "  address=$(printf '%s\\n' \"$identity\" | sed -nE 's/.*(([[:xdigit:]]{2}:){5}[[:xdigit:]]{2}).*/\\1/p' | head -n 1 | tr '[:upper:]' '[:lower:]')\n"
                + "  [ -n \"$address\" ] || continue\n"
                + "  capacity=$(cat \"$battery/capacity\" 2>/dev/null)\n"
                + "  case \"$capacity\" in ''|*[!0-9]*) continue ;; esac\n"
                + "  printf '%s=%s\\n' \"$address\" \"$capacity\"\n"
                + "done"
        ]
        running: false

        stdout: SplitParser {
            onRead: data => controlCenter.recordBluetoothFallbackBattery(data)
        }

        onExited: function(exitCode) {
            if (exitCode === 0)
                controlCenter.bluetoothFallbackBatteryLevels = controlCenter.bluetoothBatteryScanPending;
        }
    }

    Process {
        id: powerProfileSetProcess
        command: ["powerprofilesctl", "set", "balanced"]
        running: false

        stdout: SplitParser {
            onRead: data => controlCenter.batteryModeLastCommandOutput = controlCenter.trimString(data)
        }

        stderr: SplitParser {
            onRead: data => controlCenter.batteryModeLastCommandOutput = controlCenter.trimString(data)
        }

        onExited: function(exitCode) {
            console.info("[PowerProfile] Apply finished:", exitCode);
            controlCenter.finishBatteryModeApply(
                exitCode === 0,
                exitCode,
                controlCenter.batteryModeLastCommandOutput,
                exitCode === 0 ? "" : controlCenter.batteryModeLastCommandOutput
            );
        }
    }

    Process {
        id: nightLightEnableProcess
        command: [
            "sh",
            "-c",
            controlCenter.hyprlandNightLight
                ? "temp=\"$1\"\n"
                    + "if ! command -v hyprsunset >/dev/null 2>&1; then exit 127; fi\n"
                    + "if hyprctl hyprsunset temperature \"$temp\" >/dev/null 2>&1; then exit 0; fi\n"
                    + "if ! command -v pgrep >/dev/null 2>&1 || ! pgrep -x hyprsunset >/dev/null 2>&1; then\n"
                    + "  if command -v setsid >/dev/null 2>&1; then\n"
                    + "    setsid hyprsunset >/dev/null 2>&1 < /dev/null &\n"
                    + "  else\n"
                    + "    nohup hyprsunset >/dev/null 2>&1 < /dev/null &\n"
                    + "  fi\n"
                    + "fi\n"
                    + "i=0\n"
                    + "while [ \"$i\" -lt 24 ]; do\n"
                    + "  if hyprctl hyprsunset temperature \"$temp\" >/dev/null 2>&1; then exit 0; fi\n"
                    + "  i=$((i + 1))\n"
                    + "  sleep 0.04\n"
                    + "done\n"
                    + "exit 1"
                : "temp=\"$1\"\n"
                    + "if ! command -v gammastep >/dev/null 2>&1; then exit 127; fi\n"
                    + "gammastep -m wayland -P -O \"$temp\" >/dev/null 2>&1",
            "tide-night-light",
            controlCenter.nightLightTemperature.toString()
        ]
        running: false

        onExited: function(exitCode) {
            if (exitCode === 0) {
                controlCenter.nightLightBusy = false;
                controlCenter.nightLightEnabled = true;
                controlCenter.nightLightModeChanged(true);
                controlCenter.requestNotification("Night Light", "Night Light enabled", controlCenter.nightLightTemperature + "K");
                return;
            }

            controlCenter.nightLightBusy = false;
            controlCenter.nightLightEnabled = false;
            controlCenter.nightLightModeChanged(false);
            controlCenter.requestNotification("Night Light", "Night Light unavailable",
                controlCenter.hyprlandNightLight
                    ? "Install hyprsunset to use Night Light."
                    : "Install gammastep to use Night Light.");
        }
    }

    Process {
        id: nightLightDisableProcess
        command: [
            "sh",
            "-c",
            controlCenter.hyprlandNightLight
                ? "hyprctl hyprsunset identity >/dev/null 2>&1 || true"
                : "if ! command -v gammastep >/dev/null 2>&1; then exit 127; fi\n"
                    + "gammastep -m wayland -x >/dev/null 2>&1 || true"
        ]
        running: false

        onExited: function(exitCode) {
            controlCenter.nightLightBusy = false;
            controlCenter.nightLightEnabled = false;
            controlCenter.nightLightModeChanged(false);
            if (exitCode === 127)
                controlCenter.requestNotification("Night Light", "Night Light unavailable",
                    controlCenter.hyprlandNightLight
                        ? "Install hyprsunset to use Night Light."
                        : "Install gammastep to use Night Light.");
            else
                controlCenter.requestNotification("Night Light", "Night Light disabled", "");
        }
    }

    Connections {
        target: SystemServices

        function onTlpStateReady(available, profile, output, errorString) {
            controlCenter.applyBatteryModeState(available, profile, output, errorString);
        }

        function onTlpSetFinished(success, exitCode, output, errorString) {
            controlCenter.finishBatteryModeApply(success, exitCode, output, errorString);
        }

        function onBrightnessSnapshotReady(value, errorString) {
            if (errorString === "")
                controlCenter.applyBrightnessSnapshot(value);
        }

        function onBrightnessSetFinished(value, success, errorString) {
            controlCenter.brightnessSetterRunning = false;
            if (success)
                controlCenter.applyBrightnessSnapshot(value);
            if (success && Math.abs(controlCenter.pendingBrightness - controlCenter.lastAppliedBrightness) >= 0.01)
                brightnessApplyTimer.restart();
        }

        function onVolumeSnapshotReady(value, muted, errorString) {
            if (errorString === "")
                controlCenter.applyVolumeSnapshot(value);
        }

        function onVolumeSetFinished(value, success, errorString) {
            controlCenter.volumeSetterRunning = false;
            if (success)
                controlCenter.applyVolumeSnapshot(value);
            if (success && Math.abs(controlCenter.pendingVolume - controlCenter.lastAppliedVolume) >= 0.01)
                volumeApplyTimer.restart();
        }
    }

    Timer {
        id: brightnessApplyTimer
        interval: 55
        repeat: false
        onTriggered: controlCenter.flushBrightness(false)
    }

    Timer {
        id: volumeApplyTimer
        interval: 55
        repeat: false
        onTriggered: controlCenter.flushVolume(false)
    }

    Timer {
        id: audioOutputRefreshTimer
        interval: 180
        repeat: false
        onTriggered: SystemServices.requestVolume()
    }

    PwObjectTracker {
        objects: controlCenter.audioOutputValues
    }

    Timer {
        id: sliderIntroTimer
        interval: controlCenter.sliderIntroDelay
        repeat: false

        onTriggered: {
            controlCenter.sliderIntroPending = false;
            controlCenter.displayedBrightness = controlCenter.localBrightness;
            controlCenter.displayedVolume = controlCenter.localVolume;
        }
    }

    Timer {
        id: batteryModeRefreshTimer
        interval: 1500
        repeat: true
        onTriggered: {
            if (controlCenter.batteryModeRefreshPollsRemaining <= 0) {
                stop();
                return;
            }

            controlCenter.batteryModeRefreshPollsRemaining -= 1;
            controlCenter.refreshBatteryModeState();

            if (controlCenter.batteryModeRefreshPollsRemaining <= 0)
                stop();
        }
    }

    Timer {
        id: bluetoothScanStopTimer
        interval: 8000
        repeat: false
        onTriggered: {
            if (controlCenter.bluetoothAdapter && controlCenter.bluetoothAdapter.discovering)
                controlCenter.bluetoothAdapter.discovering = false;
            controlCenter.bluetoothInfoMessage = "";
        }
    }

    Timer {
        id: bluetoothBatteryRefreshTimer
        interval: 30000
        repeat: true
        running: controlCenter.bluetoothEnabled && controlCenter.showCondition
        onTriggered: controlCenter.refreshBluetoothBatteryLevels()
    }

    Timer {
        id: batteryDrawerSettleTimer
        interval: 300
        repeat: false
        onTriggered: controlCenter.batteryDrawerSettling = false
    }

    Connections {
        target: wifiControllerReady ? wifiController : null

        function onEnabledChanged() {
            if (!controlCenter.wifiEnabled)
                controlCenter.clearWifiPrompt();
        }
    }

    Connections {
        target: bluetoothAdapter

        function onEnabledChanged() {
            if (!controlCenter.bluetoothAdapter.enabled) {
                controlCenter.bluetoothPairAndConnectPath = "";
                controlCenter.bluetoothInfoMessage = "";
                controlCenter.bluetoothError = "";
                controlCenter.bluetoothFallbackBatteryLevels = ({});
                bluetoothScanStopTimer.stop();
            } else
                controlCenter.refreshBluetoothBatteryLevels();
        }

        function onDiscoveringChanged() {
            if (!controlCenter.bluetoothAdapter.discovering)
                bluetoothScanStopTimer.stop();
        }
    }

    Connections {
        target: controlCenter.bluetoothAdapter ? controlCenter.bluetoothAdapter.devices : null

        function onValuesChanged() {
            controlCenter.refreshBluetoothBatteryLevels();
        }
    }

    Connections {
        target: bluetoothPairingAgentReady ? bluetoothPairingAgent : null

        function onRequestChanged() {
            controlCenter.bluetoothPendingSecretValue = "";
            if (controlCenter.bluetoothPairingActive) {
                controlCenter.bluetoothError = "";
                controlCenter.setConnectivityPanelOpen("bluetooth", true);
            }
        }

        function onRegistrationErrorChanged() {
            if (!controlCenter.bluetoothPairingAgentReady)
                return;

            if (!controlCenter.bluetoothPairingAgent.registered
                    && controlCenter.bluetoothPairingAgent.registrationError.length > 0
                    && controlCenter.bluetoothPanelOpen) {
                controlCenter.bluetoothError = controlCenter.bluetoothPairingAgent.registrationError;
            }
        }
    }

    Column {
        anchors.fill: parent
        spacing: 12

        Item {
            width: parent.width
            height: 28

            Item {
                anchors.left: parent.left
                anchors.leftMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                width: 220
                height: parent.height

                Text {
                    id: timeLabel
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: currentTime
                    color: controlCenter.textPrimary
                    font.pixelSize: 19
                    font.family: heroFontFamily
                    font.weight: Font.Bold
                    font.letterSpacing: -0.45
                }

                Text {
                    anchors.left: timeLabel.right
                    anchors.leftMargin: 10
                    anchors.baseline: timeLabel.baseline
                    text: currentDateLabel
                    color: textSecondary
                    font.pixelSize: 12
                    font.family: textFontFamily
                    font.weight: Font.Medium
                }
            }

            Row {
                anchors.right: parent.right
                anchors.rightMargin: 2
                anchors.verticalCenter: parent.verticalCenter
                spacing: 5

                Text {
                    text: controlCenter.chargingIconGlyph
                    color: controlCenter.textPrimary
                    font.pixelSize: 13
                    font.family: iconFontFamily
                    visible: isCharging
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    text: batteryCapacity + "%"
                    color: controlCenter.textPrimary
                    font.pixelSize: 13
                    font.family: textFontFamily
                    font.weight: Font.DemiBold
                    anchors.verticalCenter: parent.verticalCenter
                }

                Item {
                    width: 28
                    height: 14
                    anchors.verticalCenter: parent.verticalCenter

                    Rectangle {
                        anchors.fill: parent
                        anchors.rightMargin: 2
                        radius: 4
                        color: StyleTokens.transparent
                        border.color: controlCenter.textSecondary
                        border.width: 1

                        Rectangle {
                            anchors.left: parent.left
                            anchors.top: parent.top
                            anchors.bottom: parent.bottom
                            anchors.margins: 2
                            radius: 2
                            width: (parent.width - 4) * (batteryCapacity / 100.0)
                            color: {
                                if (batteryCapacity <= 10) return controlCenter.errorColor;
                                if (batteryCapacity <= 20) return controlCenter.warningColor;
                                return controlCenter.successColor;
                            }

                            Behavior on width {
                                NumberAnimation {
                                    duration: 300
                                    easing.type: Easing.OutCubic
                                }
                            }
                        }
                    }

                    Rectangle {
                        width: 2
                        height: 6
                        radius: 1
                        color: controlCenter.textSecondary
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }
        }

        Item {
            width: parent.width
            height: 80

            Row {
                id: connectivityCardsRow
                anchors.fill: parent
                spacing: 12

                Rectangle {
                    id: wifiCard
                    width: (connectivityCardsRow.width - connectivityCardsRow.spacing) / 2
                    height: connectivityCardsRow.height
                    radius: 20
                    color: StyleTokens.clearBlack
                    clip: true

                    MatteSurface {
                        anchors.fill: parent
                        radius: parent.radius
                        hovered: wifiCardMouse.containsMouse || wifiPanelOpen
                        panelColor: controlCenter.panelColor
                        moduleColor: controlCenter.moduleColor
                        moduleHover: controlCenter.moduleHover
                        borderColor: controlCenter.trackColor
                        accentColor: controlCenter.cardAccentAlt
                    }

                    MouseArea {
                        id: wifiCardMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: controlCenter.toggleConnectivityOverlay("wifi")
                    }

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 14
                        anchors.top: parent.top
                        anchors.topMargin: 12
                        text: controlCenter.networkCardGlyph
                        color: controlCenter.networkCardUsesEthernet
                            ? controlCenter.cardAccentAlt
                            : (controlCenter.wifiEnabled ? controlCenter.cardAccent : controlCenter.textSecondary)
                        font.pixelSize: 18
                        font.family: iconFontFamily
                    }

                    Rectangle {
                        id: wifiSwitchTrack
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        anchors.top: parent.top
                        anchors.topMargin: 12
                        width: 34
                        height: 20
                        radius: 10
                        color: controlCenter.networkCardEnabled
                            ? controlCenter.successColor : controlCenter.textSecondary

                        Behavior on color {
                            ColorAnimation {
                                duration: StyleTokens.durationFast
                            }
                        }

                        Rectangle {
                            width: 16
                            height: 16
                            radius: 8
                            y: 2
                            x: controlCenter.networkCardEnabled ? 16 : 2
                            color: controlCenter.selectedTextColor

                            Behavior on x {
                                NumberAnimation {
                                    duration: 140
                                    easing.type: Easing.OutCubic
                                }
                            }
                        }

                        MouseArea {
                            id: wifiToggleArea
                            anchors.fill: parent
                            enabled: controlCenter.networkCardUsesEthernet
                                ? networkStatus.managerAvailable && !networkStatus.ethernetBusy
                                : wifiSupported && wifiAvailable && !wifiBusy
                            onClicked: controlCenter.toggleNetworkCard()
                        }
                    }

                    Item {
                        id: wifiDetailButton
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        anchors.bottomMargin: 8
                        height: 30

                        Text {
                            anchors.left: parent.left
                            anchors.right: wifiChevron.left
                            anchors.rightMargin: 8
                            anchors.top: parent.top
                            text: controlCenter.networkCardTitle
                            color: textPrimary
                            font.pixelSize: 13
                            font.family: textFontFamily
                            font.weight: Font.DemiBold
                            elide: Text.ElideRight
                        }

                        Text {
                            anchors.left: parent.left
                            anchors.right: wifiChevron.left
                            anchors.rightMargin: 8
                            anchors.bottom: parent.bottom
                            text: controlCenter.networkCardStatusText
                            color: controlCenter.textSecondary
                            font.pixelSize: 10
                            font.family: textFontFamily
                            font.weight: Font.Medium
                            elide: Text.ElideRight
                        }

                        Text {
                            id: wifiChevron
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            text: "›"
                            color: wifiPanelOpen ? "#c7c9cf" : controlCenter.textSecondary
                            font.pixelSize: 17
                            font.family: textFontFamily
                            font.weight: Font.DemiBold
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: controlCenter.toggleConnectivityOverlay("wifi")
                        }
                    }
                }

                Rectangle {
                    id: bluetoothCard
                    width: (connectivityCardsRow.width - connectivityCardsRow.spacing) / 2
                    height: connectivityCardsRow.height
                    radius: 20
                    color: StyleTokens.clearBlack
                    clip: true

                    MatteSurface {
                        anchors.fill: parent
                        radius: parent.radius
                        hovered: bluetoothCardMouse.containsMouse || bluetoothPanelOpen
                        panelColor: controlCenter.panelColor
                        moduleColor: controlCenter.moduleColor
                        moduleHover: controlCenter.moduleHover
                        borderColor: controlCenter.trackColor
                        accentColor: controlCenter.cardAccentAlt
                    }

                    MouseArea {
                        id: bluetoothCardMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: controlCenter.toggleConnectivityOverlay("bluetooth")
                    }

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 14
                        anchors.top: parent.top
                        anchors.topMargin: 12
                        text: bluetoothGlyph
                        color: bluetoothEnabled ? cardAccent : controlCenter.textSecondary
                        font.pixelSize: 18
                        font.family: iconFontFamily
                    }

                    Rectangle {
                        id: bluetoothSwitchTrack
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        anchors.top: parent.top
                        anchors.topMargin: 12
                        width: 34
                        height: 20
                        radius: 10
                        color: bluetoothEnabled ? controlCenter.successColor : controlCenter.textSecondary

                        Behavior on color {
                            ColorAnimation {
                                duration: StyleTokens.durationFast
                            }
                        }

                        Rectangle {
                            width: 16
                            height: 16
                            radius: 8
                            y: 2
                            x: bluetoothEnabled ? 16 : 2
                            color: controlCenter.selectedTextColor

                            Behavior on x {
                                NumberAnimation {
                                    duration: 140
                                    easing.type: Easing.OutCubic
                                }
                            }
                        }

                        MouseArea {
                            id: bluetoothToggleArea
                            anchors.fill: parent
                            enabled: bluetoothAvailable && !bluetoothBusy
                            onClicked: controlCenter.toggleBluetoothEnabled()
                        }
                    }

                    Item {
                        id: bluetoothDetailButton
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        anchors.bottomMargin: 8
                        height: 30

                        MouseArea {
                            anchors.fill: parent
                            onClicked: controlCenter.toggleConnectivityOverlay("bluetooth")
                        }

                        Item {
                            anchors.left: parent.left
                            anchors.right: bluetoothChevron.left
                            anchors.rightMargin: 7
                            height: parent.height

                            Text {
                                anchors.left: parent.left
                                anchors.right: bluetoothDeviceCounter.visible ? bluetoothDeviceCounter.left : parent.right
                                anchors.rightMargin: 8
                                anchors.top: parent.top
                                text: "Bluetooth"
                                color: controlCenter.textPrimary
                                font.pixelSize: 13
                                font.family: controlCenter.textFontFamily
                                font.weight: Font.DemiBold
                                elide: Text.ElideRight
                            }

                            Text {
                                id: bluetoothDeviceCounter
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.topMargin: 2
                                visible: controlCenter.bluetoothConnectedDevices.length > 1
                                text: (controlCenter.bluetoothSelectedDeviceIndex + 1)
                                    + "/" + controlCenter.bluetoothConnectedDevices.length + " ↻"
                                color: bluetoothDeviceCycleArea.containsMouse ? controlCenter.textPrimary
                                    : controlCenter.cardAccent
                                font.pixelSize: 10
                                font.family: controlCenter.textFontFamily
                                font.weight: Font.DemiBold
                            }

                            Text {
                                anchors.left: parent.left
                                anchors.right: bluetoothBatteryLabel.visible ? bluetoothBatteryLabel.left : parent.right
                                anchors.rightMargin: bluetoothBatteryLabel.visible ? 8 : 0
                                anchors.bottom: parent.bottom
                                text: controlCenter.bluetoothStatusText
                                color: controlCenter.textSecondary
                                font.pixelSize: 10
                                font.family: controlCenter.textFontFamily
                                font.weight: Font.Medium
                                elide: Text.ElideRight
                            }

                            Text {
                                id: bluetoothBatteryLabel
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                visible: !!controlCenter.bluetoothSelectedDevice
                                text: controlCenter.bluetoothStatusBatteryPercent >= 0
                                    ? controlCenter.bluetoothStatusBatteryPercent + "%" : "—"
                                color: controlCenter.bluetoothStatusBatteryPercent >= 0
                                    ? controlCenter.bluetoothBatteryColor(controlCenter.bluetoothStatusBatteryPercent)
                                    : controlCenter.textSecondary
                                font.pixelSize: 10
                                font.family: controlCenter.textFontFamily
                                font.weight: Font.DemiBold

                                Behavior on color {
                                    ColorAnimation {
                                        duration: StyleTokens.durationFast
                                    }
                                }
                            }

                            MouseArea {
                                id: bluetoothDeviceCycleArea
                                anchors.fill: parent
                                enabled: bluetoothDeviceCounter.visible
                                hoverEnabled: enabled
                                cursorShape: Qt.PointingHandCursor
                                onClicked: controlCenter.cycleBluetoothDevice()
                            }
                        }

                        Text {
                            id: bluetoothChevron
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            text: "›"
                            color: bluetoothPanelOpen ? "#c7c9cf" : controlCenter.textSecondary
                            font.pixelSize: 17
                            font.family: textFontFamily
                            font.weight: Font.DemiBold
                        }
                    }
                }
            }
        }

        Item {
            id: batteryDrawer
            readonly property real cardWidth: (width - connectivityCardsRow.spacing) / 2
            readonly property real modeSlotWidth: 44
            readonly property real openDistance: controlCenter.batteryModeCardHeight
                + controlCenter.batteryDrawerContentGap

            width: parent.width
            height: controlCenter.batteryDrawerHandleHeight
                + controlCenter.batteryDrawerProgress * openDistance
            clip: true

            Rectangle {
                id: batteryModeCard
                anchors.left: parent.left
                y: -height + controlCenter.batteryDrawerProgress * height
                width: batteryDrawer.cardWidth
                height: controlCenter.batteryModeCardHeight
                radius: 20
                color: StyleTokens.clearBlack
                visible: controlCenter.tlpControlsEnabled
                opacity: controlCenter.tlpControlsEnabled ? Math.min(1, controlCenter.batteryDrawerProgress * 1.35) : 0
                clip: true

                MatteSurface {
                    anchors.fill: parent
                    radius: parent.radius
                    hovered: controlCenter.batteryModeSliderDragging
                    panelColor: controlCenter.panelColor
                    moduleColor: controlCenter.moduleColor
                    moduleHover: controlCenter.moduleHover
                    borderColor: controlCenter.trackColor
                    accentColor: controlCenter.cardAccentAlt
                }

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 14
                    anchors.top: parent.top
                    anchors.topMargin: 11
                    text: "Battery"
                    color: textPrimary
                    font.pixelSize: 13
                    font.family: textFontFamily
                    font.weight: Font.DemiBold
                }

                Text {
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    anchors.top: parent.top
                    anchors.topMargin: 12
                    width: Math.max(0, parent.width - 88)
                    text: controlCenter.batteryModeError.length > 0
                        ? controlCenter.batteryModeError
                        : (controlCenter.batteryModeInfoMessage.length > 0
                            ? controlCenter.batteryModeInfoMessage
                            : controlCenter.batteryModeStatusText)
                    color: controlCenter.batteryModeError.length > 0 ? controlCenter.errorColor : controlCenter.textSecondary
                    horizontalAlignment: Text.AlignRight
                    font.pixelSize: 9
                    font.family: textFontFamily
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                }

                Item {
                    id: batteryModeCarousel
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 8
                    height: 34
                    clip: true

                    Item {
                        id: batteryModeItems
                        width: batteryDrawer.modeSlotWidth * 3
                        height: parent.height
                        x: batteryModeCarousel.width / 2
                            - batteryDrawer.modeSlotWidth / 2
                            - controlCenter.batteryModeIndex * batteryDrawer.modeSlotWidth
                            + controlCenter.batteryModeDragOffset

                        Behavior on x {
                            enabled: !controlCenter.batteryModeSliderDragging

                            NumberAnimation {
                                duration: 180
                                easing.type: Easing.OutCubic
                            }
                        }

                        Repeater {
                            model: 3

                            delegate: Item {
                                x: index * batteryDrawer.modeSlotWidth
                                width: batteryDrawer.modeSlotWidth
                                height: batteryModeCarousel.height
                                opacity: index === controlCenter.batteryModeIndex ? 1 : 0.42

                                Behavior on opacity {
                                    NumberAnimation {
                                        duration: 140
                                        easing.type: Easing.OutCubic
                                    }
                                }

                                Rectangle {
                                    anchors.centerIn: parent
                                    width: index === controlCenter.batteryModeIndex ? 32 : 28
                                    height: index === controlCenter.batteryModeIndex ? 28 : 24
                                    radius: 12
                                    color: index === controlCenter.batteryModeIndex ? controlCenter.textPrimary : controlCenter.moduleColor

                                    Behavior on width {
                                        NumberAnimation {
                                            duration: 140
                                            easing.type: Easing.OutCubic
                                        }
                                    }

                                    Behavior on height {
                                        NumberAnimation {
                                            duration: 140
                                            easing.type: Easing.OutCubic
                                        }
                                    }

                                    Behavior on color {
                                        ColorAnimation {
                                            duration: 140
                                        }
                                    }

                                    Text {
                                        anchors.centerIn: parent
                                        text: controlCenter.batteryModeGlyphs[index]
                                        color: index === controlCenter.batteryModeIndex ? controlCenter.moduleColor : controlCenter.textSecondary
                                        font.pixelSize: index === controlCenter.batteryModeIndex ? 15 : 13
                                        font.family: iconFontFamily
                                    }
                                }
                            }
                        }
                    }

                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        width: 22
                        height: 2
                        radius: 1
                        color: controlCenter.textSecondary
                        opacity: 0.75
                    }

                    MouseArea {
                        anchors.fill: parent
                        property real startX: 0
                        property int startIndex: 1
                        property bool moved: false

                        function clampDrag(delta) {
                            return Math.max(-batteryDrawer.modeSlotWidth, Math.min(batteryDrawer.modeSlotWidth, delta));
                        }

                        onPressed: function(mouse) {
                            startX = mouse.x;
                            startIndex = controlCenter.batteryModeIndex;
                            moved = false;
                            controlCenter.batteryModeInfoMessage = "";
                            controlCenter.batteryModeError = "";
                            controlCenter.batteryModeSliderDragging = true;
                            controlCenter.batteryModeDragOffset = 0;
                        }

                        onPositionChanged: function(mouse) {
                            if (!pressed)
                                return;

                            const delta = mouse.x - startX;
                            if (!moved && Math.abs(delta) < 4)
                                return;

                            moved = true;
                            controlCenter.batteryModeDragOffset = clampDrag(delta);
                        }

                        onReleased: function(mouse) {
                            const delta = mouse.x - startX;
                            let nextIndex = startIndex;

                            if (delta <= -18)
                                nextIndex = Math.min(2, startIndex + 1);
                            else if (delta >= 18)
                                nextIndex = Math.max(0, startIndex - 1);
                            else if (mouse.x < width / 2 - batteryDrawer.modeSlotWidth / 2)
                                nextIndex = Math.max(0, startIndex - 1);
                            else if (mouse.x > width / 2 + batteryDrawer.modeSlotWidth / 2)
                                nextIndex = Math.min(2, startIndex + 1);

                            controlCenter.batteryModeSliderDragging = false;
                            controlCenter.batteryModeDragOffset = 0;
                            controlCenter.selectBatteryMode(nextIndex);
                        }

                        onCanceled: {
                            controlCenter.batteryModeSliderDragging = false;
                            controlCenter.batteryModeDragOffset = 0;
                            controlCenter.setBatteryModeVisualIndex(controlCenter.batteryModeAppliedIndex, true);
                        }
                    }
                }
            }

            Rectangle {
                id: quickTogglesCard
                x: controlCenter.tlpControlsEnabled ? batteryDrawer.cardWidth + connectivityCardsRow.spacing : 0
                y: batteryModeCard.y
                width: batteryDrawer.cardWidth
                height: controlCenter.batteryModeCardHeight
                radius: 20
                color: StyleTokens.clearBlack
                opacity: Math.min(1, controlCenter.batteryDrawerProgress * 1.35)
                clip: true
                readonly property real toggleIconTop: 12
                readonly property real toggleIconBoxHeight: 32
                readonly property real toggleLabelTop: 55

                Behavior on x {
                    NumberAnimation {
                        duration: 180
                        easing.type: Easing.OutCubic
                    }
                }

                MatteSurface {
                    anchors.fill: parent
                    radius: parent.radius
                    hovered: focusButtonMouse.containsMouse || nightLightButtonMouse.containsMouse
                    pressed: focusButtonMouse.pressed || nightLightButtonMouse.pressed
                    panelColor: controlCenter.panelColor
                    moduleColor: controlCenter.moduleColor
                    moduleHover: controlCenter.moduleHover
                    borderColor: controlCenter.trackColor
                    accentColor: controlCenter.cardAccentAlt
                }

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: parent.verticalCenter
                    width: 1
                    height: parent.height - 34
                    radius: 1
                    color: "#1cffffff"
                }

                Item {
                    id: focusButton
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: parent.width / 2
                    property real slashProgress: controlCenter.focusEnabled ? 1 : 0
                    property color iconColor: controlCenter.focusEnabled ? controlCenter.textPrimary : controlCenter.textPrimary

                    Behavior on slashProgress {
                        NumberAnimation {
                            duration: 830
                            easing.type: Easing.OutCubic
                        }
                    }

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 4
                        radius: 16
                        color: focusButtonMouse.containsMouse ? "#08ffffff" : StyleTokens.clearBlack

                        Behavior on color {
                            ColorAnimation {
                                duration: StyleTokens.durationFast
                            }
                        }
                    }

                    MouseArea {
                        id: focusButtonMouse
                        anchors.fill: parent
                        enabled: !controlCenter.focusBusy
                        hoverEnabled: true
                        onClicked: controlCenter.toggleFocus()
                    }

                    Item {
                        id: focusIconSlot
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: quickTogglesCard.toggleIconTop
                        width: parent.width
                        height: quickTogglesCard.toggleIconBoxHeight

                        Shape {
                            id: focusIcon
                            anchors.centerIn: parent
                            width: 24
                            height: 24
                            scale: focusButtonMouse.pressed ? 0.94 : 1.0
                            opacity: controlCenter.focusBusy ? 0.5 : 1.0
                            preferredRendererType: Shape.CurveRenderer

                            Behavior on scale {
                                NumberAnimation {
                                    duration: 120
                                    easing.type: Easing.OutCubic
                                }
                            }

                            ShapePath {
                                fillColor: StyleTokens.transparent
                                strokeColor: focusButton.iconColor
                                strokeWidth: 2
                                capStyle: ShapePath.RoundCap
                                joinStyle: ShapePath.RoundJoin

                                PathSvg {
                                    path: "M22 17H2a3 3 0 0 0 3-3V9a7 7 0 0 1 14 0v5a3 3 0 0 0 3 3zm-8.27 4a2 2 0 0 1-3.46 0"
                                }
                            }

                            ShapePath {
                                fillColor: StyleTokens.transparent
                                strokeColor: focusButton.iconColor
                                strokeWidth: 2.1
                                capStyle: ShapePath.RoundCap
                                joinStyle: ShapePath.RoundJoin

                                PathMove {
                                    x: 1
                                    y: 1
                                }

                                PathLine {
                                    x: 1 + 22 * focusButton.slashProgress
                                    y: 1 + 22 * focusButton.slashProgress
                                }
                            }
                        }
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: quickTogglesCard.toggleLabelTop
                        width: parent.width
                        text: "Silent"
                        color: controlCenter.focusEnabled ? controlCenter.textPrimary : controlCenter.textSecondary
                        horizontalAlignment: Text.AlignHCenter
                        font.pixelSize: 10
                        font.family: textFontFamily
                        font.weight: Font.Medium
                        elide: Text.ElideRight
                        opacity: controlCenter.focusBusy ? 0.5 : 1.0
                    }
                }

                Item {
                    id: nightLightButton
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: parent.width / 2

                    MouseArea {
                        id: nightLightButtonMouse
                        anchors.fill: parent
                        enabled: !controlCenter.nightLightBusy
                        hoverEnabled: true
                        onClicked: controlCenter.toggleNightLight()
                    }

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 4
                        radius: 16
                        color: nightLightButtonMouse.containsMouse ? "#08ffffff" : StyleTokens.clearBlack

                        Behavior on color {
                            ColorAnimation {
                                duration: StyleTokens.durationFast
                            }
                        }
                    }

                    Item {
                        id: nightLightIconSlot
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: quickTogglesCard.toggleIconTop
                        width: parent.width
                        height: quickTogglesCard.toggleIconBoxHeight

                        Text {
                            anchors.centerIn: parent
                            anchors.verticalCenterOffset: 1
                            text: controlCenter.nightLightGlyph
                            color: "#45000000"
                            font.pixelSize: 29
                            font.family: iconFontFamily
                            scale: nightLightButtonMouse.pressed ? 0.94 : 1.0
                            opacity: controlCenter.nightLightBusy ? 0.1 : 0.22
                        }

                        Text {
                            id: nightLightIcon
                            anchors.centerIn: parent
                            text: controlCenter.nightLightGlyph
                            color: controlCenter.nightLightEnabled ? controlCenter.textPrimary : controlCenter.textPrimary
                            font.pixelSize: 29
                            font.family: iconFontFamily
                            scale: nightLightButtonMouse.pressed ? 0.94 : 1.0
                            opacity: controlCenter.nightLightBusy ? 0.5 : 1.0

                            Behavior on scale {
                                NumberAnimation {
                                    duration: 120
                                    easing.type: Easing.OutCubic
                                }
                            }
                        }
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: quickTogglesCard.toggleLabelTop
                        width: parent.width
                        text: "Night mode"
                        color: controlCenter.nightLightEnabled ? controlCenter.textPrimary : controlCenter.textSecondary
                        horizontalAlignment: Text.AlignHCenter
                        font.pixelSize: 10
                        font.family: textFontFamily
                        font.weight: Font.Medium
                        elide: Text.ElideRight
                        opacity: controlCenter.nightLightBusy ? 0.5 : 1.0
                    }
                }
            }

            Rectangle {
                id: batteryDrawerTunnelShade
                anchors.left: parent.left
                anchors.top: parent.top
                width: batteryDrawer.cardWidth
                height: Math.max(1, controlCenter.batteryDrawerContentGap * 0.35)
                z: 6
                opacity: Math.min(0.34, controlCenter.batteryDrawerProgress * 0.45)
                gradient: Gradient {
                    GradientStop {
                        position: 0
                        color: "#9a000000"
                    }
                    GradientStop {
                        position: 1
                        color: StyleTokens.clearBlack
                    }
                }
            }

            Item {
                id: batteryDrawerHandle
                anchors.left: parent.left
                anchors.right: parent.right
                y: controlCenter.batteryDrawerProgress * batteryDrawer.openDistance
                height: controlCenter.batteryDrawerHandleHeight
                z: 10

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 8
                    width: 48
                    height: 5
                    radius: 3
                    color: controlCenter.batteryDrawerOpen ? controlCenter.textPrimary : controlCenter.textSecondary
                    opacity: 0.88
                }

                MouseArea {
                    id: batteryDrawerHandleArea
                    anchors.fill: parent
                    property real pointerGrabOffset: 0
                    property bool moved: false
                    property bool suppressClick: false

                    function pointerY(mouse) {
                        return batteryDrawerHandle.mapToItem(controlCenter, mouse.x, mouse.y).y;
                    }

                    function itemTop(item) {
                        return item.mapToItem(controlCenter, 0, 0).y;
                    }

                    onPressed: function(mouse) {
                        batteryDrawerSettleTimer.stop();
                        controlCenter.batteryDrawerSettling = false;
                        pointerGrabOffset = pointerY(mouse) - itemTop(batteryDrawerHandle);
                        moved = false;
                        suppressClick = false;
                        controlCenter.batteryDrawerDragging = true;
                    }

                    onPositionChanged: function(mouse) {
                        const nextHandleY = pointerY(mouse) - pointerGrabOffset - itemTop(batteryDrawer);
                        if (!moved && Math.abs(nextHandleY - batteryDrawerHandle.y) < 4)
                            return;

                        moved = true;
                        suppressClick = true;
                        controlCenter.batteryDrawerProgress = controlCenter.clamp01(nextHandleY / batteryDrawer.openDistance);
                    }

                    onReleased: {
                        controlCenter.batteryDrawerDragging = false;
                        if (moved)
                            controlCenter.setBatteryDrawerOpen(controlCenter.batteryDrawerProgress >= 0.55);
                    }

                    onCanceled: {
                        controlCenter.batteryDrawerDragging = false;
                        controlCenter.setBatteryDrawerOpen(controlCenter.batteryDrawerOpen);
                    }

                    onClicked: {
                        if (suppressClick) {
                            suppressClick = false;
                            return;
                        }

                        controlCenter.toggleBatteryDrawer();
                    }
                }
            }
        }

        ControlSliderCard {
            id: brightnessCard
            width: parent.width
            height: 76
            title: "Display"
            iconText: controlCenter.brightnessIconGlyph
            iconFontFamily: controlCenter.iconFontFamily
            textFontFamily: controlCenter.textFontFamily
            value: controlCenter.displayedBrightness
            knobSize: controlCenter.sliderKnobSize
            panelColor: controlCenter.panelColor
            moduleColor: controlCenter.moduleColor
            moduleHover: controlCenter.moduleHover
            trackColor: controlCenter.trackColor
            textPrimary: controlCenter.textPrimary
            textSecondary: controlCenter.textSecondary
            accentColor: controlCenter.cardAccent
            selectedTextColor: controlCenter.selectedTextColor

            onInteractionStarted: {
                if (controlCenter.sliderIntroPending) {
                    sliderIntroTimer.stop();
                    controlCenter.sliderIntroPending = false;
                    controlCenter.displayedBrightness = controlCenter.localBrightness;
                    controlCenter.displayedVolume = controlCenter.localVolume;
                }
            }
            onValueMoved: function(value) {
                controlCenter.queueBrightness(value);
            }
            onCommitRequested: {
                brightnessApplyTimer.stop();
                controlCenter.flushBrightness(true);
            }
            onCancelRequested: SystemServices.requestBrightness()
        }

        ControlSliderCard {
            id: volumeCard
            width: parent.width
            height: 76
            title: "Sound"
            iconText: controlCenter.volumeIconGlyph
            iconFontFamily: controlCenter.iconFontFamily
            textFontFamily: controlCenter.textFontFamily
            value: controlCenter.displayedVolume
            knobSize: controlCenter.sliderKnobSize
            panelColor: controlCenter.panelColor
            moduleColor: controlCenter.moduleColor
            moduleHover: controlCenter.moduleHover
            trackColor: controlCenter.trackColor
            textPrimary: controlCenter.textPrimary
            textSecondary: controlCenter.textSecondary
            accentColor: controlCenter.cardAccent
            selectedTextColor: controlCenter.selectedTextColor

            onInteractionStarted: {
                if (controlCenter.sliderIntroPending) {
                    sliderIntroTimer.stop();
                    controlCenter.sliderIntroPending = false;
                    controlCenter.displayedBrightness = controlCenter.localBrightness;
                    controlCenter.displayedVolume = controlCenter.localVolume;
                }
            }
            onValueMoved: function(value) {
                controlCenter.queueVolume(value);
            }
            onCommitRequested: {
                volumeApplyTimer.stop();
                controlCenter.flushVolume(true);
            }
            onCancelRequested: SystemServices.requestVolume()

            Item {
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.top: parent.top
                anchors.topMargin: 7
                width: Math.min(250, parent.width - 92)
                height: 28
                z: 4

                Rectangle {
                    anchors.fill: parent
                    radius: 10
                    color: audioOutputButtonArea.containsMouse
                        ? controlCenter.moduleHover
                        : StyleTokens.clearBlack

                    Behavior on color {
                        ColorAnimation {
                            duration: StyleTokens.durationFast
                        }
                    }
                }

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.right: audioOutputChevron.left
                    anchors.rightMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    text: controlCenter.audioOutputLabel(Pipewire.defaultAudioSink)
                    color: controlCenter.textSecondary
                    font.pixelSize: 10
                    font.family: controlCenter.textFontFamily
                    font.weight: Font.Medium
                    horizontalAlignment: Text.AlignRight
                    elide: Text.ElideRight
                }

                Text {
                    id: audioOutputChevron
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: controlCenter.audioOutputDrawerOpen ? "⌃" : "⌄"
                    color: controlCenter.audioOutputDrawerOpen
                        ? controlCenter.textPrimary
                        : controlCenter.textSecondary
                    font.pixelSize: 13
                    font.family: controlCenter.textFontFamily
                    font.weight: Font.DemiBold
                }

                MouseArea {
                    id: audioOutputButtonArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: controlCenter.audioOutputDrawerOpen = !controlCenter.audioOutputDrawerOpen
                }
            }
        }

        Rectangle {
            id: audioOutputDrawer
            width: parent.width
            height: controlCenter.audioOutputDrawerHeight
            visible: controlCenter.audioOutputDrawerOpen
            radius: 20
            color: StyleTokens.clearBlack
            clip: true

            MatteSurface {
                anchors.fill: parent
                radius: parent.radius
                panelColor: controlCenter.panelColor
                moduleColor: controlCenter.moduleColor
                moduleHover: controlCenter.moduleHover
                borderColor: controlCenter.trackColor
                accentColor: controlCenter.cardAccentAlt
            }

            ListView {
                id: audioOutputList
                anchors.fill: parent
                anchors.margins: 8
                clip: true
                spacing: 4
                model: controlCenter.audioOutputValues
                boundsBehavior: Flickable.StopAtBounds

                delegate: Rectangle {
                    id: audioOutputRow
                    required property var modelData
                    readonly property bool selected: modelData === Pipewire.defaultAudioSink
                    width: audioOutputList.width
                    height: 34
                    radius: 12
                    color: selected
                        ? Qt.tint(controlCenter.moduleColor, Qt.rgba(1, 1, 1, 0.10))
                        : (audioOutputRowArea.containsMouse ? controlCenter.moduleHover : StyleTokens.clearBlack)

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 12
                        anchors.right: audioOutputSelectedMark.left
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: controlCenter.audioOutputLabel(audioOutputRow.modelData)
                        color: audioOutputRow.selected ? controlCenter.textPrimary : controlCenter.textSecondary
                        font.pixelSize: 11
                        font.family: controlCenter.textFontFamily
                        font.weight: audioOutputRow.selected ? Font.DemiBold : Font.Medium
                        elide: Text.ElideRight
                    }

                    Text {
                        id: audioOutputSelectedMark
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        text: "✓"
                        visible: audioOutputRow.selected
                        color: controlCenter.cardAccentAlt
                        font.pixelSize: 13
                        font.family: controlCenter.textFontFamily
                        font.weight: Font.Bold
                    }

                    MouseArea {
                        id: audioOutputRowArea
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: controlCenter.selectAudioOutput(audioOutputRow.modelData)
                    }
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width
                    height: 34
                    visible: controlCenter.audioOutputValues.length === 0
                    color: StyleTokens.clearBlack

                    Text {
                        anchors.centerIn: parent
                        text: Pipewire.ready ? "No audio outputs found" : "Loading audio outputs…"
                        color: controlCenter.textSecondary
                        font.pixelSize: 11
                        font.family: controlCenter.textFontFamily
                        font.weight: Font.Medium
                    }
                }

                Rectangle {
                    anchors.right: parent.right
                    anchors.rightMargin: 2
                    width: 3
                    height: Math.max(18, audioOutputList.height * audioOutputList.height / Math.max(1, audioOutputList.contentHeight))
                    y: audioOutputList.contentHeight <= audioOutputList.height
                        ? 0
                        : (audioOutputList.height - height)
                            * audioOutputList.contentY
                            / (audioOutputList.contentHeight - audioOutputList.height)
                    radius: 2
                    color: controlCenter.textSecondary
                    opacity: audioOutputList.contentHeight > audioOutputList.height ? 0.7 : 0
                }
            }
        }
    }

}
