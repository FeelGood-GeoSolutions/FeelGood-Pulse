pragma Translator: FeelGoodPulse

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.qfield
import Theme

// Edits sound and haptic feedback of a single action.
FeedbackPopup {
    id: editor

    // The main plugin item, providing catalog, cfg(), setCfg(), playSound() ...
    property var feedback: null
    property string actionId: ""
    property var action: null
    property var cur: ({})

    signal browseRequested(string actionId)

    readonly property var catalog: feedback ? feedback.catalog : null
    readonly property var patterns: catalog ? catalog.patterns : []
    readonly property var soundChoices: catalog ? catalog.sounds.concat([{ id: "custom", name: qsTranslate("FeelGoodPulse", "My own file…") }]) : []

    title: action ? action.title : ""
    modal: true

    Paths {
        id: paths
    }

    function edit(id) {
        actionId = id;
        action = catalog.actionById(id);
        syncUi();
        open();
    }

    // Reads the stored configuration back into the controls
    function syncUi() {
        if (actionId === "")
            return;
        cur = feedback.cfg(actionId);
        soundCombo.currentIndex = Math.max(0, catalog.indexById(soundChoices, cur.sound));
        hapticCombo.currentIndex = Math.max(0, catalog.indexById(patterns, cur.haptic));
        volumeRow.value = Math.round(cur.volume * 100);
    }

    function set(key, value) {
        feedback.setCfg(actionId, key, value);
        syncUi();
    }

    ScrollView {
        id: scroll
        anchors.fill: parent
        contentWidth: availableWidth
        clip: true

        ColumnLayout {
            width: scroll.availableWidth
            spacing: 10

            Label {
                Layout.fillWidth: true
                text: editor.action ? editor.action.description : ""
                font: Theme.tipFont
                color: Theme.secondaryTextColor
                wrapMode: Text.WordWrap
            }

            // ── sound ────────────────────────────────────────────────────
            SwitchRow {
                id: soundSwitch
                text: qsTranslate("FeelGoodPulse", "Play sound")
                checked: editor.cur.soundEnabled === true
                onToggled: function (checked) {
                    editor.set("soundEnabled", checked);
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8
                enabled: soundSwitch.checked
                opacity: enabled ? 1 : 0.5

                QfComboBox {
                    id: soundCombo
                    Layout.fillWidth: true
                    model: editor.soundChoices
                    textRole: "name"
                    onActivated: function (index) {
                        var choice = editor.soundChoices[index].id;
                        editor.set("sound", choice);
                        if (choice === "custom" && !editor.cur.customPath)
                            editor.browseRequested(editor.actionId);
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    visible: editor.cur.sound === "custom"
                    spacing: 6

                    Label {
                        Layout.fillWidth: true
                        text: editor.cur.customPath ? paths.fileName(editor.cur.customPath) : qsTranslate("FeelGoodPulse", "No file selected")
                        font: Theme.defaultFont
                        color: editor.cur.customPath ? Theme.mainTextColor : Theme.secondaryTextColor
                        elide: Text.ElideMiddle
                    }

                    QfButton {
                        text: qsTranslate("FeelGoodPulse", "Browse…")
                        onClicked: editor.browseRequested(editor.actionId)
                    }
                }

                Label {
                    Layout.fillWidth: true
                    visible: editor.cur.sound === "custom" && editor.cur.customPath !== ""
                    text: editor.cur.customPath || ""
                    font: Theme.tipFont
                    color: Theme.secondaryTextColor
                    wrapMode: Text.WrapAnywhere
                    maximumLineCount: 2
                    elide: Text.ElideLeft
                }

                SliderRow {
                    id: volumeRow
                    text: qsTranslate("FeelGoodPulse", "Volume")
                    from: 0
                    to: 100
                    stepSize: 5
                    suffixText: "%"
                    onMoved: function (value) {
                        editor.set("volume", value / 100);
                    }
                }

                QfButton {
                    Layout.fillWidth: true
                    text: qsTranslate("FeelGoodPulse", "Test sound")
                    bgcolor: "transparent"
                    color: Theme.mainColor
                    onClicked: editor.feedback.playSound(editor.actionId)
                }
            }

            // ── haptic ───────────────────────────────────────────────────
            SwitchRow {
                id: hapticSwitch
                Layout.topMargin: 6
                text: qsTranslate("FeelGoodPulse", "Vibrate")
                checked: editor.cur.hapticEnabled === true
                onToggled: function (checked) {
                    editor.set("hapticEnabled", checked);
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8
                enabled: hapticSwitch.checked
                opacity: enabled ? 1 : 0.5

                QfComboBox {
                    id: hapticCombo
                    Layout.fillWidth: true
                    model: editor.patterns
                    textRole: "name"
                    onActivated: function (index) {
                        editor.set("haptic", editor.patterns[index].id);
                        editor.feedback.playHaptic(editor.cur.haptic);
                    }
                }

                QfButton {
                    Layout.fillWidth: true
                    text: qsTranslate("FeelGoodPulse", "Test vibration")
                    bgcolor: "transparent"
                    color: Theme.mainColor
                    onClicked: editor.feedback.playHaptic(editor.cur.haptic)
                }

                Label {
                    Layout.fillWidth: true
                    visible: !editor.feedback || !editor.feedback.hapticSupported
                    text: qsTranslate("FeelGoodPulse", "This device does not report vibration support.")
                    font: Theme.tipFont
                    color: "#e67e22"
                    wrapMode: Text.WordWrap
                }
            }

            QfButton {
                Layout.fillWidth: true
                Layout.topMargin: 10
                text: qsTranslate("FeelGoodPulse", "Reset to default")
                bgcolor: "transparent"
                color: Theme.secondaryTextColor
                onClicked: {
                    editor.feedback.resetAction(editor.actionId);
                    editor.syncUi();
                }
            }
        }
    }
}
