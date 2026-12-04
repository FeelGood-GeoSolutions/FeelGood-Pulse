pragma Translator: FeelGoodPulse

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.qfield
import Theme

// Main settings popup: the list of actions and the general options.
FeedbackPopup {
    id: popup

    // The main plugin item (catalog, cfg(), setCfg(), editAction() ...)
    property var feedback: null
    // The plugin's persistent settings
    property var settings: null

    readonly property var catalog: feedback ? feedback.catalog : null

    title: qsTranslate("FeelGoodPulse", "FeelGood Pulse")

    // Flat list of group headers followed by their actions
    function listRows() {
        var rows = [];
        for (var g = 0; g < catalog.groups.length; g++) {
            rows.push({ header: catalog.groups[g].name });
            for (var a = 0; a < catalog.actions.length; a++) {
                if (catalog.actions[a].group === catalog.groups[g].id)
                    rows.push({ action: catalog.actions[a] });
            }
        }
        return rows;
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        QfTabBar {
            id: tabBar
            Layout.fillWidth: true
            Layout.preferredHeight: defaultHeight
            model: [qsTranslate("FeelGoodPulse", "Actions"), qsTranslate("FeelGoodPulse", "General")]
            currentIndex: 0
        }

        StackLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            currentIndex: tabBar.currentIndex

            // ── Tab 0: actions ───────────────────────────────────────
            ColumnLayout {
                spacing: 6

                Label {
                    Layout.fillWidth: true
                    text: qsTranslate("FeelGoodPulse", "Tap an action to choose its sound and vibration. Use the icons to switch them on or off quickly.")
                    font: Theme.tipFont
                    color: Theme.secondaryTextColor
                    wrapMode: Text.WordWrap
                }

                ListView {
                    id: actionList
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 2
                    model: popup.listRows()
                    ScrollBar.vertical: QfScrollBar {
                        verticalPadding: 15
                    }

                    delegate: Item {
                        id: entry

                        readonly property bool isHeader: modelData.header !== undefined

                        width: actionList.width
                        height: isHeader ? 38 : 64

                        Label {
                            visible: entry.isHeader
                            anchors.left: parent.left
                            anchors.leftMargin: 6
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 4
                            text: entry.isHeader ? modelData.header : ""
                            font: Theme.strongFont
                            color: Theme.mainColor
                        }

                        // Created only for action rows
                        Loader {
                            anchors.fill: parent
                            active: !entry.isHeader

                            sourceComponent: Component {
                                ActionRow {
                                    action: modelData.action
                                    feedback: popup.feedback
                                }
                            }
                        }
                    }
                }
            }

            // ── Tab 1: general ───────────────────────────────────────
            ScrollView {
                id: generalScroll
                contentWidth: availableWidth
                clip: true

                ColumnLayout {
                    width: generalScroll.availableWidth
                    spacing: 10

                    SwitchRow {
                        text: qsTranslate("FeelGoodPulse", "Sound feedback")
                        checked: popup.settings.soundMaster
                        onToggled: function (checked) {
                            popup.settings.soundMaster = checked;
                        }
                    }

                    SliderRow {
                        enabled: popup.settings.soundMaster
                        opacity: enabled ? 1 : 0.5
                        text: qsTranslate("FeelGoodPulse", "Volume")
                        from: 0
                        to: 100
                        stepSize: 5
                        suffixText: "%"
                        value: Math.round(popup.settings.masterVolume * 100)
                        onMoved: function (value) {
                            popup.settings.masterVolume = value / 100;
                        }
                    }

                    SwitchRow {
                        Layout.topMargin: 6
                        text: qsTranslate("FeelGoodPulse", "Vibration feedback")
                        checked: popup.settings.hapticMaster
                        onToggled: function (checked) {
                            popup.settings.hapticMaster = checked;
                        }
                    }

                    SliderRow {
                        enabled: popup.settings.hapticMaster
                        opacity: enabled ? 1 : 0.5
                        text: qsTranslate("FeelGoodPulse", "Strength")
                        from: 50
                        to: 200
                        stepSize: 10
                        suffixText: "%"
                        value: Math.round(popup.settings.hapticScale * 100)
                        onMoved: function (value) {
                            popup.settings.hapticScale = value / 100;
                        }
                    }

                    Label {
                        Layout.fillWidth: true
                        visible: !popup.feedback.hapticSupported
                        text: qsTranslate("FeelGoodPulse", "This device does not report vibration support. Sounds still work.")
                        font: Theme.tipFont
                        color: "#e67e22"
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        Layout.topMargin: 6
                        text: qsTranslate("FeelGoodPulse", "Accuracy target")
                        font: Theme.strongFont
                        color: Theme.mainTextColor
                    }

                    SliderRow {
                        text: qsTranslate("FeelGoodPulse", "Target")
                        from: 1
                        to: 300
                        stepSize: 1
                        suffixText: " cm"
                        value: popup.settings.accuracyTargetCm
                        onMoved: function (value) {
                            popup.settings.accuracyTargetCm = value;
                        }
                    }

                    Label {
                        Layout.fillWidth: true
                        text: qsTranslate("FeelGoodPulse", "How precise must your GPS position be before the “Accuracy target reached” action plays? Smaller values are stricter: 1–5 cm needs an RTK receiver, around 100 cm (1 m) is realistic for a phone's built-in GPS.")
                        font: Theme.tipFont
                        color: Theme.secondaryTextColor
                        wrapMode: Text.WordWrap
                    }

                    SwitchRow {
                        Layout.topMargin: 6
                        text: qsTranslate("FeelGoodPulse", "Show toolbar button")
                        checked: popup.settings.toolbarButton
                        onToggled: function (checked) {
                            popup.settings.toolbarButton = checked;
                        }
                    }

                    Label {
                        Layout.fillWidth: true
                        text: qsTranslate("FeelGoodPulse", "Tip: press and hold the toolbar button to mute or unmute all feedback. The settings are also available from the plugin manager.")
                        font: Theme.tipFont
                        color: Theme.secondaryTextColor
                        wrapMode: Text.WordWrap
                    }

                    QfButton {
                        Layout.fillWidth: true
                        Layout.topMargin: 6
                        text: qsTranslate("FeelGoodPulse", "Reset all actions to defaults")
                        bgcolor: "transparent"
                        color: Theme.secondaryTextColor
                        onClicked: popup.feedback.openResetDialog()
                    }
                }
            }
        }
    }
}
