pragma Translator: FeelGoodPulse

import QtQuick
import QtQuick.Controls
import QtCore

import org.qfield
import Theme

import "components" as Components

// Sound & haptic feedback for QField actions.
//
// This file contains the event engine: it listens to QField, decides which
// action happened and plays the configured feedback. The settings user
// interface lives in components/.
Item {
    id: plugin

    property var mainWindow: null

    // QField items the plugin listens to. They are created after plugins are
    // loaded, so they are looked up by object name until all are found.
    property var positionSource: null
    property var identifyForm: null
    property var stateMachine: null
    property var dashBoard: null
    property var trackings: null
    property var cloudProjectsModel: null
    property var screenLocker: null
    // Found through other items
    property var digitizingToolbar: null
    property var overlayFeatureForm: null
    property var embeddedFeatureForm: null

    // property name -> QField object name
    readonly property var targetNames: ({
            "positionSource": "positionSource",
            "identifyForm": "featureForm",
            "stateMachine": "stateMachine",
            "dashBoard": "dashBoard",
            "trackings": "trackings",
            "cloudProjectsModel": "cloudProjectsModel",
            "screenLocker": "screenLocker"
        })
    property int embeddedSearches: 0
    // forms already searched for save buttons, and the buttons found
    property var scannedForms: []
    property var saveButtons: []

    readonly property var catalog: catalogItem
    readonly property var positionActions: ["fixAcquired", "fixLost", "rtkFixed", "rtkLost", "accuracyReached"]
    // Minimum time (ms) between two triggers of an action. QFieldCloud can
    // report a push and a download as finished at the same time.
    readonly property var debounceMs: ({
            "cloudSyncDone": 2000,
            "cloudSyncFailed": 2000
        })

    // ── state ─────────────────────────────────────────────────────────────────
    // per-action overrides of the catalog defaults, as stored in the settings
    property var userCfg: ({})
    // resolved configuration per action, rebuilt when userCfg changes
    property var cfgCache: ({})
    // bumped on every change so that the UI re-reads cfg()
    property int cfgRevision: 0
    property bool hapticSupported: true
    property string pickerActionId: ""

    // event bookkeeping
    property var lastFired: ({})
    property bool gnssBaselineSet: false
    property bool lastFixValid: false
    property int lastQuality: 0
    property bool accuracyArmed: true
    property int lastSocketState: 0
    property int lastNtripState: 0
    property string lastIdentifyState: "Hidden"
    property var hapticQueue: []

    // Settings user interface, created the first time it is needed so that
    // loading a project stays fast
    property var mainPopup: null
    property var actionEditor: null
    property var soundPicker: null
    property var resetDialog: null

    // one audio player per distinct sound file
    property var players: ({})
    property var preloadQueue: []

    Settings {
        id: pluginSettings
        category: "FeelGoodFeedback"

        property bool soundMaster: true
        property bool hapticMaster: true
        property real masterVolume: 1.0
        property real hapticScale: 1.0
        property int accuracyTargetCm: 100
        property bool toolbarButton: true
        property string lastSoundPath: ""
        property string actionsJson: "{}"
    }

    Components.Catalog {
        id: catalogItem
    }

    Components.Paths {
        id: paths
    }

    // ── configuration ─────────────────────────────────────────────────────────
    function loadCfg() {
        try {
            var parsed = JSON.parse(pluginSettings.actionsJson);
            userCfg = parsed && typeof parsed === "object" ? parsed : {};
        } catch (e) {
            userCfg = {};
        }
        cfgCache = {};
        cfgRevision++;
    }

    // Effective configuration of an action: stored overrides on top of defaults
    function cfg(id) {
        if (cfgCache[id])
            return cfgCache[id];
        var def = catalog.actionById(id);
        var o = userCfg[id] || {};
        // Settings saved with sounds that no longer exist fall back to the default
        var knownSound = o.sound === "custom" || catalog.soundById(o.sound) !== null;
        var resolved = {
            soundEnabled: o.soundEnabled === true,
            sound: knownSound ? o.sound : (def.sound !== "" ? def.sound : catalog.sounds[0].id),
            customPath: o.customPath !== undefined ? o.customPath : "",
            volume: o.volume !== undefined ? o.volume : 1.0,
            hapticEnabled: o.hapticEnabled === true,
            haptic: o.haptic !== undefined ? o.haptic : (def.haptic !== "" ? def.haptic : "short")
        };
        cfgCache[id] = resolved;
        return resolved;
    }

    // Applies a change to a copy of the stored overrides and saves it
    function updateCfg(change) {
        var all = JSON.parse(JSON.stringify(userCfg));
        change(all);
        userCfg = all;
        cfgCache = {};
        pluginSettings.actionsJson = JSON.stringify(all);
        cfgRevision++;
        schedulePreload();
    }

    function setCfg(id, key, value) {
        updateCfg(function (all) {
            all[id] = all[id] || {};
            all[id][key] = value;
        });
    }

    function resetAction(id) {
        updateCfg(function (all) {
            delete all[id];
        });
    }

    function resetAll() {
        updateCfg(function (all) {
            for (var id in all)
                delete all[id];
        });
    }

    // True if any of the given actions would currently play something
    function anyActive(ids) {
        for (var i = 0; i < ids.length; i++) {
            var c = cfg(ids[i]);
            if ((pluginSettings.soundMaster && c.soundEnabled) || (pluginSettings.hapticMaster && c.hapticEnabled))
                return true;
        }
        return false;
    }

    function toast(message) {
        if (mainWindow)
            mainWindow.displayToast(message);
    }

    function toggleMute() {
        var mute = pluginSettings.soundMaster || pluginSettings.hapticMaster;
        pluginSettings.soundMaster = !mute;
        pluginSettings.hapticMaster = !mute;
        toast(mute ? qsTranslate("FeelGoodPulse", "Sound and vibration feedback muted") : qsTranslate("FeelGoodPulse", "Sound and vibration feedback enabled"));
    }

    // ── sound ─────────────────────────────────────────────────────────────────
    function soundUrl(id) {
        var c = cfg(id);
        if (!c.soundEnabled)
            return "";
        if (c.sound === "custom")
            return c.customPath !== "" ? paths.toUrl(c.customPath) : "";
        return Qt.resolvedUrl("sounds/" + c.sound + ".wav").toString();
    }

    Component {
        id: playerComp

        Components.AudioPlayer {
            onPlaybackFailed: function (message) {
                plugin.toast(qsTranslate("FeelGoodPulse", "This sound cannot be played: %1").arg(message));
            }
        }
    }

    // Many actions share a sound file, so they share its player as well
    function playerFor(url) {
        var key = url.toString();
        if (!players[key])
            players[key] = playerComp.createObject(plugin, {
                "source": url
            });
        return players[key];
    }

    // Plays the sound of an action, regardless of the master switch
    function playSound(id) {
        var url = soundUrl(id);
        if (url === "")
            return;
        var player = playerFor(url);
        player.volume = Math.max(0, Math.min(1, pluginSettings.masterVolume * cfg(id).volume));
        player.play();
    }

    // Loads the sounds in use one at a time shortly after startup, so the
    // first playback has no delay without slowing down project loading.
    function schedulePreload() {
        var wanted = {};
        var queue = [];
        for (var i = 0; i < catalog.actions.length; i++) {
            var url = soundUrl(catalog.actions[i].id);
            if (url !== "" && !wanted[url]) {
                wanted[url] = true;
                queue.push(url);
            }
        }
        for (var key in players) {
            if (!wanted[key]) {
                players[key].destroy();
                delete players[key];
            }
        }
        preloadQueue = queue;
        preloadDelay.restart();
    }

    Timer {
        id: preloadDelay
        interval: 4000
        onTriggered: preloadTimer.start()
    }

    Timer {
        id: preloadTimer
        interval: 250
        repeat: true
        onTriggered: {
            if (plugin.preloadQueue.length === 0) {
                stop();
                return;
            }
            var queue = plugin.preloadQueue.slice();
            plugin.playerFor(queue.shift());
            plugin.preloadQueue = queue;
        }
    }

    // ── haptics ───────────────────────────────────────────────────────────────
    // The pattern alternates vibration and pause durations (ms)
    function playHaptic(patternId) {
        var p = catalog.patternById(patternId);
        if (!p)
            return;
        hapticTimer.stop();
        hapticQueue = p.steps.map(function (ms, i) {
            return i % 2 === 0 ? Math.max(10, Math.round(ms * pluginSettings.hapticScale)) : ms;
        });
        runHapticStep();
    }

    function runHapticStep() {
        if (hapticQueue.length === 0)
            return;
        var queue = hapticQueue.slice();
        var on = queue.shift();
        platformUtilities.vibrate(on);
        if (queue.length > 0) {
            var gap = queue.shift();
            hapticQueue = queue;
            hapticTimer.interval = on + gap;
            hapticTimer.restart();
        } else {
            hapticQueue = [];
        }
    }

    Timer {
        id: hapticTimer
        onTriggered: plugin.runHapticStep()
    }

    // QfPlatformUtilities::Vibrate is flag 1 << 9
    function detectHaptics() {
        return (platformUtilities.capabilities & 512) !== 0;
    }

    // ── triggering ────────────────────────────────────────────────────────────
    // Single entry point used by every event hook
    function trigger(id) {
        if (!pluginSettings.soundMaster && !pluginSettings.hapticMaster)
            return;
        var now = Date.now();
        var wait = debounceMs[id] || 0;
        if (wait > 0) {
            if (lastFired[id] !== undefined && now - lastFired[id] < wait)
                return;
            lastFired[id] = now;
        }
        var c = cfg(id);
        if (pluginSettings.soundMaster && c.soundEnabled)
            playSound(id);
        if (pluginSettings.hapticMaster && c.hapticEnabled)
            playHaptic(c.haptic);
    }

    // Project loading changes the layer and mode, which is no reason for feedback
    property bool loadingProject: false

    // ── event detection ───────────────────────────────────────────────────────
    // The rubberband model reports exactly which vertices were inserted or
    // removed, so adding and removing can be told apart from the clean-up that
    // QField does when a geometry is confirmed or cancelled, without any delay:
    // adding or undoing a vertex always works at index 1 or later, while a
    // reset removes everything starting at index 0. Frozen means the geometry
    // is already finished.
    function handleVerticesInserted(index, count) {
        var rb = digitizingToolbar.rubberbandModel;
        if (index >= 1 && count === 1 && !rb.frozen)
            trigger("vertexAdded");
    }

    function handleVerticesRemoved(index, count) {
        var rb = digitizingToolbar.rubberbandModel;
        if (index >= 1 && count === 1 && !rb.frozen)
            trigger("vertexRemoved");
    }

    // The first position after (re)connecting only sets the baseline
    function resetGnssBaseline() {
        gnssBaselineSet = false;
        accuracyArmed = true;
        if (positionSource) {
            lastSocketState = positionSource.deviceSocketState;
            lastNtripState = positionSource.ntripState;
        }
    }

    function evaluatePosition() {
        // Position updates arrive constantly, so do nothing if no action needs them
        if (!positionSource || !positionSource.active || !anyActive(positionActions)) {
            gnssBaselineSet = false;
            return;
        }
        var pi = positionSource.positionInformation;
        if (!pi)
            return;
        var valid = pi.isValid === true;
        var quality = pi.quality;
        var hacc = pi.haccValid ? pi.hacc : -1;
        var target = pluginSettings.accuracyTargetCm / 100;
        // NMEA quality 4 is an RTK fixed solution
        if (gnssBaselineSet) {
            if (valid !== lastFixValid)
                trigger(valid ? "fixAcquired" : "fixLost");
            if (valid && (quality === 4) !== (lastQuality === 4))
                trigger(quality === 4 ? "rtkFixed" : "rtkLost");
        }

        // Fires once when the target is reached and re-arms once the accuracy
        // is clearly worse again, so jitter around the target does not repeat it
        if (valid && hacc >= 0) {
            if (accuracyArmed && hacc <= target) {
                accuracyArmed = false;
                if (gnssBaselineSet)
                    trigger("accuracyReached");
            } else if (!accuracyArmed && hacc > target * 1.5) {
                accuracyArmed = true;
            }
        } else {
            accuracyArmed = true;
        }

        lastFixValid = valid;
        lastQuality = quality;
        gnssBaselineSet = true;
    }

    // QAbstractSocket::ConnectedState = 3. Leaving it for any other state counts
    // as a disconnect: TCP receivers reconnect on their own and go straight to
    // the connecting state without ever reporting "unconnected".
    function evaluateSocketState() {
        var state = positionSource.deviceSocketState;
        if (state === lastSocketState)
            return;
        if (state === 3)
            trigger("gnssConnected");
        else if (lastSocketState === 3)
            trigger("gnssDisconnected");
        lastSocketState = state;
    }

    // QfPositioning::NtripState::Connected = 2
    function evaluateNtripState() {
        var state = positionSource.ntripState;
        if (state === lastNtripState)
            return;
        if (state === 2)
            trigger("ntripConnected");
        else if (lastNtripState === 2)
            trigger("ntripLost");
        lastNtripState = state;
    }

    onPositionSourceChanged: resetGnssBaseline()
    onIdentifyFormChanged: lastIdentifyState = identifyForm ? identifyForm.state : "Hidden"

    // ── locating QField items ─────────────────────────────────────────────────
    function findItem(root, predicate, depth, all) {
        if (!root || depth > 12)
            return null;
        if (predicate(root)) {
            if (!all)
                return root;
            // an item can be reached both as a child and as a contentItem
            if (all.indexOf(root) === -1)
                all.push(root);
        }
        var kids = root.children || [];
        for (var i = 0; i < kids.length; i++) {
            var hit = findItem(kids[i], predicate, depth + 1, all);
            if (hit)
                return hit;
        }
        if (root.contentItem && root.contentItem !== root)
            return findItem(root.contentItem, predicate, depth + 1, all);
        return null;
    }

    // The forms emit nothing when saving is refused because of field rules, they
    // only show a (translated) toast. Their save buttons are watched instead.
    function isSaveButton(item) {
        return (item.isVisible !== undefined && item.iconSource !== undefined) || (item.isLastPage !== undefined && item.isCurrentPageConstraintHardValid !== undefined);
    }

    function scanSaveButtons() {
        var forms = [overlayFeatureForm, embeddedFeatureForm];
        for (var i = 0; i < forms.length; i++) {
            if (!forms[i] || scannedForms.indexOf(forms[i]) !== -1)
                continue;
            scannedForms.push(forms[i]);
            var found = [];
            findItem(forms[i], isSaveButton, 0, found);
            var entries = saveButtons.slice();
            for (var j = 0; j < found.length; j++)
                entries.push({ "button": found[j], "form": forms[i] });
            saveButtons = entries;
        }
    }

    // True if tapping this button now is refused because of hard constraints
    function saveWouldBeBlocked(entry) {
        var b = entry.button;
        if (entry.form.state === "ReadOnly")
            return false;
        if (b.isLastPage !== undefined)
            return !b.isCurrentPageConstraintHardValid || (b.isLastPage && !entry.form.model.constraintsHardValid);
        return !entry.form.model.constraintsHardValid;
    }

    // Returns true once everything is found (or can't be found)
    function resolveTargets() {
        var complete = true;
        for (var prop in targetNames) {
            if (!plugin[prop])
                plugin[prop] = iface.findItemByObjectName(targetNames[prop]);
            complete = complete && !!plugin[prop];
        }

        if (!digitizingToolbar || !overlayFeatureForm) {
            var overlay = iface.findItemByObjectName("overlayFeatureFormDrawer");
            if (overlay) {
                overlayFeatureForm = overlay.featureForm;
                digitizingToolbar = overlay.digitizingToolbar;
            }
        }

        // Walking the form's item tree is comparatively expensive, so only try a few times
        if (identifyForm && !embeddedFeatureForm && embeddedSearches < 3) {
            embeddedSearches++;
            embeddedFeatureForm = findItem(identifyForm, function (item) {
                return item.featureCreated !== undefined && typeof item.save === "function" && typeof item.confirm === "function";
            }, 0);
        }
        scanSaveButtons();

        return complete && !!digitizingToolbar && !!overlayFeatureForm && (!!embeddedFeatureForm || embeddedSearches >= 3);
    }

    Timer {
        id: resolveTimer
        interval: 1000
        repeat: true
        property int attempts: 0
        onTriggered: {
            attempts++;
            if (plugin.resolveTargets() || attempts >= 20)
                stop();
        }
    }

    // ── event hooks ───────────────────────────────────────────────────────────
    Connections {
        target: plugin.digitizingToolbar

        function onConfirmed() {
            plugin.trigger("geometryConfirmed");
        }
        function onCancel() {
            plugin.trigger("digitizingCancelled");
        }
    }

    // The digitizing and measuring modes use different rubberbands
    Connections {
        target: plugin.digitizingToolbar ? plugin.digitizingToolbar.rubberbandModel : null

        function onVerticesInserted(index, count) {
            plugin.handleVerticesInserted(index, count);
        }
        function onVerticesRemoved(index, count) {
            plugin.handleVerticesRemoved(index, count);
        }
    }

    // The form used for adding features and the one used for editing them
    Instantiator {
        model: [plugin.overlayFeatureForm, plugin.embeddedFeatureForm]

        delegate: Connections {
            target: modelData

            function onConfirmed() {
                plugin.trigger("featureSaved");
            }
            function onCancelled() {
                plugin.trigger("featureDiscarded");
            }
        }
    }

    // Tapping save while a field breaks its rules. The state is read on press,
    // because a successful save changes the form before the click is reported.
    Instantiator {
        model: plugin.saveButtons

        delegate: Connections {
            property bool blocked: false

            target: modelData.button

            function onPressed() {
                blocked = plugin.saveWouldBeBlocked(modelData);
            }
            function onClicked() {
                if (blocked)
                    plugin.trigger("featureSaveBlocked");
                blocked = false;
            }
        }
    }

    Connections {
        target: plugin.identifyForm

        function onStateChanged() {
            var state = plugin.identifyForm.state;
            if (state !== "Hidden" && plugin.lastIdentifyState === "Hidden" && !plugin.loadingProject)
                plugin.trigger("featureIdentified");
            plugin.lastIdentifyState = state;
        }
    }

    Connections {
        target: plugin.positionSource

        function onPositionInformationChanged() {
            plugin.evaluatePosition();
        }
        function onActiveChanged() {
            plugin.resetGnssBaseline();
        }
        function onDeviceSocketStateChanged() {
            plugin.evaluateSocketState();
        }
        function onNtripStateChanged() {
            plugin.evaluateNtripState();
        }
    }

    Connections {
        target: plugin.stateMachine

        function onStateChanged() {
            if (!plugin.loadingProject)
                plugin.trigger("modeChanged");
        }
    }

    Connections {
        target: plugin.dashBoard

        function onActiveLayerChanged() {
            if (!plugin.loadingProject)
                plugin.trigger("layerChanged");
        }
    }

    Connections {
        target: plugin.trackings

        function onLayerInTrackingChanged(layer, tracking) {
            plugin.trigger(tracking ? "trackingStarted" : "trackingStopped");
        }
    }

    Connections {
        target: plugin.cloudProjectsModel

        function onPushFinished(projectId, isDownloadingProject, hasError, errorString) {
            plugin.trigger(hasError ? "cloudSyncFailed" : "cloudSyncDone");
        }
        function onProjectDownloaded(projectId, projectName, projectOwner, hasError, errorString) {
            plugin.trigger(hasError ? "cloudSyncFailed" : "cloudSyncDone");
        }
    }

    Connections {
        target: plugin.screenLocker

        function onEnabledChanged() {
            if (!plugin.loadingProject)
                plugin.trigger("screenLockChanged");
        }
    }

    Connections {
        target: iface

        function onLoadProjectTriggered(path, name) {
            plugin.loadingProject = true;
        }
        function onLoadProjectEnded(path, name) {
            plugin.loadingProject = false;
            plugin.trigger("projectLoaded");
        }
        function onPrintEnded(success, folderPath) {
            if (success)
                plugin.trigger("layoutPrinted");
        }
    }

    // ── user interface ────────────────────────────────────────────────────────
    QfToolButton {
        id: toolButton
        iconSource: "icon.svg"
        iconColor: Theme.mainColor
        bgcolor: Theme.darkGray
        round: true
        visible: pluginSettings.toolbarButton
        onClicked: plugin.openUI()
        onPressAndHold: plugin.toggleMute()
    }

    // Creates the popup in property `name` on first use
    function lazy(name, component) {
        if (!plugin[name])
            plugin[name] = component.createObject(plugin);
        return plugin[name];
    }

    function openUI() {
        lazy("mainPopup", mainPopupComp).open();
    }

    // Called by QField from the plugin manager
    function configure() {
        openUI();
    }

    function editAction(id) {
        lazy("actionEditor", actionEditorComp).edit(id);
    }

    function openResetDialog() {
        lazy("resetDialog", resetDialogComp).open();
    }

    Component {
        id: mainPopupComp

        Components.MainPopup {
            mainWindow: plugin.mainWindow
            feedback: plugin
            settings: pluginSettings
        }
    }

    Component {
        id: actionEditorComp

        Components.ActionEditor {
            mainWindow: plugin.mainWindow
            feedback: plugin

            onBrowseRequested: function (id) {
                plugin.pickerActionId = id;
                var current = plugin.cfg(id).customPath;
                plugin.lazy("soundPicker", soundPickerComp).openAt(current !== "" ? current : pluginSettings.lastSoundPath);
            }
        }
    }

    Component {
        id: soundPickerComp

        Components.SoundPicker {
            mainWindow: plugin.mainWindow

            onFileChosen: function (path) {
                pluginSettings.lastSoundPath = path;
                plugin.setCfg(plugin.pickerActionId, "customPath", path);
                plugin.setCfg(plugin.pickerActionId, "sound", "custom");
                plugin.actionEditor.syncUi();
            }
        }
    }

    Component {
        id: resetDialogComp

        QfDialog {
            parent: plugin.mainWindow ? plugin.mainWindow.contentItem : null
            title: qsTranslate("FeelGoodPulse", "Reset all actions")

            Label {
                width: parent.width
                wrapMode: Text.WordWrap
                text: qsTranslate("FeelGoodPulse", "Restore the default sounds and vibrations for all actions? Your custom sound selections will be forgotten.")
                font: Theme.defaultFont
                color: Theme.mainTextColor
            }

            onAccepted: {
                plugin.resetAll();
                plugin.toast(qsTranslate("FeelGoodPulse", "Defaults restored"));
            }
        }
    }

    Component.onCompleted: {
        loadCfg();
        hapticSupported = detectHaptics();
        iface.addItemToPluginsToolbar(toolButton);
        mainWindow = iface.mainWindow();
        if (!resolveTargets())
            resolveTimer.start();
        schedulePreload();
    }
}
